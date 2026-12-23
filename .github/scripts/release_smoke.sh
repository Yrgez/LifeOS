#!/usr/bin/env bash
# Проверка того самого release APK (R8, AOT) на Android 12 — последней версии для Galaxy S10. Интеграционные тесты идут
# на отладочной сборке и Android 14 и не видят ни того, что вырезал R8, ни отличий старой системы.
# Нужен эмулятор google_apis (adb root): журнал и расписание приложения читаются прямо из его каталога.
set -euo pipefail

apk=$1
pkg=io.github.yrgez.catenna
data=/data/data/$pkg
receiver=$pkg/dev.catenna.local_reminders.ReminderReceiver

app_log() { adb shell cat "$data/databases/catenna-diagnostics.log" 2>/dev/null || true; }
# время ближайшего будильника приложения, мс от эпохи
alarm_at() { adb shell dumpsys alarm | grep -oE "type 0 origWhen [0-9]+ whenElapsed -?[0-9]+ $pkg" | awk '{print $4}' | sort -u || true; }

fail() {
  echo "::error::$1"
  echo '--- журнал приложения'; app_log | tail -60
  echo '--- сбои'; adb logcat -d -b crash | tail -60 || true
  echo '--- будильники'; adb shell dumpsys alarm | grep "$pkg" | head -20 || true
  echo '--- уведомления'; adb shell dumpsys notification --noredact | grep "$pkg" | head -20 || true
  exit 1
}

# wait_for <что ждём> <команда> — до минуты
wait_for() {
  for _ in $(seq 60); do
    if "${@:2}"; then echo "ok: $1"; return; fi
    sleep 1
  done
  fail "не дождались: $1"
}

started() { [ "$(app_log | grep -c '\[app\] ready')" -ge "$1" ]; }
resumed() { [ "$(adb shell dumpsys activity activities | grep -cE "esumedActivity.*$pkg/\.$1")" -ge 1 ]; }
notified() { [ "$(adb shell dumpsys notification --noredact | grep -cF "$1")" -ge 1 ]; }
alarm_is() { [ "$(alarm_at)" = "$1" ]; }

no_errors() {
  if app_log | grep -E '^[^ ]+ E \['; then fail 'в журнале приложения есть ошибки'; fi
  if adb logcat -d -b crash | grep -F "$pkg"; then fail 'приложение упало'; fi
}

adb root
adb wait-for-device
adb shell cmd alarm set-timezone Asia/Dubai # UTC+4, без летнего времени
adb logcat -c
adb install "$apk"

echo '== Запуск: база, ключи, плагины'
adb shell am start -W -n "$pkg/.MainActivity"
wait_for 'приложение запустилось' started 1
no_errors

echo '== Пояснение Health Connect — отдельный экран, а не второе приложение над той же базой'
handlers=$(adb shell cmd package query-activities --brief -a androidx.health.ACTION_SHOW_PERMISSIONS_RATIONALE -p "$pkg" | grep -oE "$pkg/[.A-Za-z]+" | sort -u)
[ "$handlers" = "$pkg/.HealthRationaleActivity" ] || fail "пояснение открывает: $handlers"
adb shell am start -W -n "$handlers"
wait_for 'пояснение открыто' resumed HealthRationaleActivity
no_errors

echo '== Напоминания: пропущенное показать, следующее поставить, после смены пояса — то же местное время'
adb shell am force-stop "$pkg"
today=$(adb shell date +%F | tr -d '\r')
later=$(date -d "$today +3 days" +%F)
cat > prefs.xml <<XML
<?xml version='1.0' encoding='utf-8' standalone='yes' ?>
<map><string name="items">[{"id":1,"at":"${today}T00:00","title":"Smoke missed","body":"b"},{"id":2,"at":"${later}T21:00","title":"Smoke later","body":"b"}]</string></map>
XML
owner=$(adb shell stat -c %u:%g "$data" | tr -d '\r')
adb shell mkdir -p "$data/shared_prefs"
adb push prefs.xml "$data/shared_prefs/catenna_local_reminders.xml"
adb shell "chown -R $owner $data/shared_prefs && chmod 660 $data/shared_prefs/catenna_local_reminders.xml && restorecon -R $data/shared_prefs"
adb shell am broadcast --include-stopped-packages -a android.intent.action.BOOT_COMPLETED -n "$receiver"
wait_for 'пропущенное сегодня показано' notified 'Smoke missed'
wait_for 'следующее — в 21:00 по местному' alarm_is "$(date -u -d "$later 17:00" +%s)000"
adb shell cmd alarm set-timezone Asia/Tokyo # UTC+9; сообщение о смене пояса рассылает сама система
wait_for 'после смены пояса — 21:00 по новому' alarm_is "$(date -u -d "$later 12:00" +%s)000"
if notified 'Smoke later'; then fail 'будущее напоминание показано раньше срока'; fi

echo '== Повторный запуск над той же базой'
adb shell am start -W -n "$pkg/.MainActivity"
wait_for 'приложение запустилось снова' started 2
no_errors
echo 'Release APK на Android 12: всё в порядке'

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

# wait_for <что ждём> <команда> — до минуты (tries — число попыток, если нужно дольше)
wait_for() {
  for _ in $(seq "${tries:-60}"); do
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

# schedule <JSON> — расписание напоминаний в хранилище плагина и «телефон включили»
schedule() {
  adb shell am force-stop "$pkg"
  cat > prefs.xml <<XML
<?xml version='1.0' encoding='utf-8' standalone='yes' ?>
<map><string name="items">$1</string></map>
XML
  adb shell mkdir -p "$data/shared_prefs"
  adb push prefs.xml "$data/shared_prefs/catenna_local_reminders.xml"
  adb shell "chown -R $owner $data/shared_prefs && chmod 660 $data/shared_prefs/catenna_local_reminders.xml && restorecon -R $data/shared_prefs"
  adb shell am broadcast --include-stopped-packages -a android.intent.action.BOOT_COMPLETED -n "$receiver"
}
owner=$(adb shell stat -c %u:%g "$data" | tr -d '\r')

echo '== Напоминания: пропущенное показать, следующее поставить, после смены пояса — то же местное время'
today=$(adb shell date +%F | tr -d '\r')
later=$(date -d "$today +3 days" +%F)
schedule "[{\"id\":1,\"at\":\"${today}T00:00\",\"title\":\"Smoke missed\",\"body\":\"b\"},{\"id\":2,\"at\":\"${later}T21:00\",\"title\":\"Smoke later\",\"body\":\"b\"}]"
wait_for 'пропущенное сегодня показано' notified 'Smoke missed'
wait_for 'следующее — в 21:00 по местному' alarm_is "$(date -u -d "$later 17:00" +%s)000"
adb shell cmd alarm set-timezone Asia/Tokyo # UTC+9; сообщение о смене пояса рассылает сама система
wait_for 'после смены пояса — 21:00 по новому' alarm_is "$(date -u -d "$later 12:00" +%s)000"
if notified 'Smoke later'; then fail 'будущее напоминание показано раньше срока'; fi

echo '== Режим сна (Doze): телефон лежит без зарядки с погашенным экраном — напоминание всё равно приходит'
adb shell dumpsys deviceidle enable
adb shell dumpsys battery unplug
adb shell input keyevent KEYCODE_SLEEP
now=$(adb shell date +%s | tr -d '\r')
schedule "[{\"id\":3,\"at\":\"$(TZ=Asia/Tokyo date -d "@$((now + 60))" +%FT%T)\",\"title\":\"Smoke doze\",\"body\":\"b\"}]"
wait_for 'будильник поставлен' alarm_is "$((now + 60))000"
adb shell dumpsys deviceidle force-idle
idle() { [ "$(adb shell dumpsys deviceidle get deep | tr -d '\r')" = IDLE ]; }
wait_for 'телефон спит' idle
came_asleep() {
  local asleep=1
  idle || asleep=0
  if notified 'Smoke doze'; then return 0; fi
  [ $asleep = 1 ] || fail 'телефон проснулся раньше напоминания — проверка ничего не доказала'
  return 1
}
tries=240 wait_for 'напоминание пришло во сне' came_asleep
echo "с опозданием не больше чем на $(($(adb shell date +%s | tr -d '\r') - now - 60)) с"
adb shell dumpsys deviceidle unforce
adb shell dumpsys battery reset
adb shell input keyevent KEYCODE_WAKEUP
adb shell wm dismiss-keyguard

echo '== Повторный запуск над той же базой; открытое пояснение Health Connect приложению не мешает'
adb shell am start -W -n "$pkg/.HealthRationaleActivity"
adb shell am start -W -n "$pkg/.MainActivity"
wait_for 'приложение запустилось снова' started 2
wait_for 'и осталось на экране' resumed MainActivity
no_errors
echo 'Release APK на Android 12: всё в порядке'

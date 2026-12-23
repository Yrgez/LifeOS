#!/usr/bin/env bash
# Интеграционные тесты на эмуляторе или телефоне с английским языком системы. Системные окна нажимает device_hands.py.
set -euo pipefail

adb shell mkdir -p /sdcard/CatennaTest
python3 .github/scripts/device_hands.py &
hands=$!
flutter test integration_test --reporter expanded &
tests=$!
finish() {
  status=$?
  kill $hands $tests 2>/dev/null || true
  # приложение называет только вид ошибки; почему отказала сама система, видно в её журнале (на эмуляторе личного в нём нет)
  if [ $status -ne 0 ]; then adb logcat -d -v time '*:E' ExternalStorage:V MediaProvider:V FuseDaemon:V vold:V | tail -n 300 || true; fi
  exit $status
}
trap finish EXIT

wait -n $hands $tests || code=$? # «руки» сами не завершаются: первыми закончились они — значит, ошибка, и тесты ждали бы зря
kill -0 $hands 2>/dev/null || { echo '::error::device_hands.py: проверка на устройстве не прошла'; exit 1; }
exit "${code:-0}"

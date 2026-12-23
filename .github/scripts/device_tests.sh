#!/usr/bin/env bash
# Интеграционные тесты на эмуляторе или телефоне с английским языком системы. Системные окна нажимает device_hands.py.
set -euo pipefail

adb shell mkdir -p /sdcard/CatennaTest
python3 .github/scripts/device_hands.py &
hands=$!
flutter test integration_test --reporter expanded &
tests=$!
trap 'kill $hands $tests 2>/dev/null || true' EXIT

wait -n $hands $tests || code=$? # «руки» сами не завершаются: первыми закончились они — значит, ошибка, и тесты ждали бы зря
kill -0 $hands 2>/dev/null || { echo '::error::device_hands.py: проверка на устройстве не прошла'; exit 1; }
exit "${code:-0}"

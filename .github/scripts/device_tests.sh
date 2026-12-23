#!/usr/bin/env bash
# Интеграционные тесты на эмуляторе или телефоне с английским языком системы. Системные окна нажимает device_hands.py.
set -euo pipefail

adb shell mkdir -p /sdcard/CatennaTest
python3 .github/scripts/device_hands.py &
hands=$!
trap 'kill $hands 2>/dev/null || true' EXIT

flutter test integration_test --reporter expanded
kill -0 $hands || { echo '::error::device_hands.py: проверка на устройстве не прошла'; exit 1; }

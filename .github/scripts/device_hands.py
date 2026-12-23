#!/usr/bin/env python3
"""«Руки» интеграционных тестов: окна выбора файла и папки — чужое приложение, изнутри Catenna их не нажать.

Тест пишет в журнал Android команду, этот сценарий на компьютере выполняет её через adb:
  @device tap <текст>   нажать доступный элемент с таким текстом (без учёта регистра), до минуты ждать его появления
  @device cancel        «Назад», пока окно выбора не закроется
  @device relaunch      запустить приложение поверх открытого окна, как это делает нажатие на уведомление
Не получилось — выход с ошибкой: device_tests.sh сразу останавливает тесты.
"""
import re
import subprocess
import sys
import time
import xml.etree.ElementTree as ET

PKG = "io.github.yrgez.catenna"


def adb(*args):
    return subprocess.run(["adb", *args], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=60).stdout.decode(errors="replace")


def nodes():
    # пока окно меняется, uiautomator отвечает ошибкой вместо разметки
    m = re.search(r"<\?xml.*</hierarchy>", adb("exec-out", "uiautomator", "dump", "/dev/tty"), re.S)
    return list(ET.fromstring(m.group(0)).iter("node")) if m else []


def tap(text):
    until = time.time() + 60
    seen = []
    while time.time() < until:
        seen = nodes() or seen
        for n in seen:
            label = (n.get("text") or n.get("content-desc") or "").strip()
            # в поле имени — тот же текст, что у файла в списке
            if label.lower() == text.lower() and n.get("enabled") == "true" and "EditText" not in n.get("class", ""):
                x1, y1, x2, y2 = map(int, re.findall(r"\d+", n.get("bounds")))
                adb("shell", "input", "tap", str((x1 + x2) // 2), str((y1 + y2) // 2))
                time.sleep(1)  # окно успевает отозваться, прежде чем искать следующее
                return
        time.sleep(1)
    labels = [(n.get("text") or n.get("content-desc"), n.get("enabled")) for n in seen if n.get("text") or n.get("content-desc")]
    sys.exit(f"не найдено: «{text}»; на экране: {labels}")


def picker_on_top():
    m = re.search(r"ResumedActivity.*?(\S+)/\S+", adb("shell", "dumpsys", "activity", "activities"))
    return m is not None and "documentsui" in m.group(1)


def wait_picker():
    until = time.time() + 30
    while not picker_on_top():
        if time.time() > until:
            sys.exit("окно выбора не открылось")
        time.sleep(0.5)


def cancel():
    wait_picker()
    for _ in range(8):
        adb("shell", "input", "keyevent", "KEYCODE_BACK")
        time.sleep(1)
        if not picker_on_top():
            return
    sys.exit("окно выбора не закрылось")


def relaunch():
    wait_picker()
    started = adb("shell", "am", "start", "-a", "android.intent.action.MAIN", "-c", "android.intent.category.LAUNCHER", "-p", PKG, "-n", f"{PKG}/.MainActivity")
    print(started, flush=True)
    # Android 14 приравнивает уведомление к значку и второго экрана не создаёт, Android 12 — создаёт
    if "Warning" in started and int(adb("shell", "getprop", "ro.build.version.sdk")) <= 31:
        sys.exit("второй экран не создавался — проверять было нечего")
    time.sleep(3)
    screens = [line.strip() for line in adb("shell", "dumpsys", "activity", "activities").splitlines() if re.search(rf"\* Hist .*{re.escape(PKG)}/\.MainActivity", line)]
    print(screens, flush=True)
    if len(screens) != 1 or not picker_on_top():
        sys.exit("второй экран приложения над той же базой остался или закрыл окно выбора")


log = subprocess.Popen(["adb", "logcat", "-v", "raw", "-T", "1", "flutter:I", "*:S"], stdout=subprocess.PIPE)
for raw in log.stdout:
    line = raw.decode(errors="replace").strip()
    if not line.startswith("@device "):
        continue
    print(line, flush=True)
    command, _, arg = line[len("@device "):].partition(" ")
    {"tap": lambda: tap(arg), "cancel": cancel, "relaunch": relaunch}[command]()
sys.exit("журнал Android прервался")

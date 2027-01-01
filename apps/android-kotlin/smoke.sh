#!/usr/bin/env bash
# Launches the app on a running emulator, waits for the list and saves a screenshot.
# This checks behaviour only. Emulator timings are not performance numbers.
set -euo pipefail
out=${1:?output directory}
mkdir -p "$out"
adb install -r app/build/outputs/apk/debug/app-debug.apk
adb logcat -c
adb shell am start -W -n com.example.pocket.kotlin/.MainActivity
for _ in $(seq 60); do
    adb logcat -d -s POCKET_READY | grep -q 'list drawn' && break
    sleep 1
done
adb logcat -d > "$out/logcat.txt"
grep -q 'POCKET_READY.*list drawn' "$out/logcat.txt"
sleep 3
adb exec-out screencap -p > "$out/light.png"
adb shell cmd uimode night yes
sleep 3
adb exec-out screencap -p > "$out/dark.png"

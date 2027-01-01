#!/usr/bin/env bash
# Launches the release app on a running Android emulator, waits for the list and saves screenshots.
# This checks behaviour only. Emulator timings are not performance numbers.
set -euo pipefail
out=${1:?output directory}
mkdir -p "$out"
adb install -r build/app/outputs/flutter-apk/app-release.apk
adb logcat -c
adb shell am start -W -n com.example.pocket.flutter/.MainActivity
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

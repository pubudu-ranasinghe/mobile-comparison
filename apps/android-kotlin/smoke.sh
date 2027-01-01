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

# Add an expense of $1.25, then swipe it away, checking the 7-day total each time.
ui() { adb shell uiautomator dump /sdcard/ui.xml >/dev/null && adb shell cat /sdcard/ui.xml | tr '>' '\n'; }
# Centre "x y" of the first node with exactly this text.
centre() {
    ui | grep -F " text=\"$1\"" | head -1 |
        sed -E 's/.*bounds="\[([0-9]+),([0-9]+)\]\[([0-9]+),([0-9]+)\]".*/\1 \2 \3 \4/' |
        awk '{print int(($1+$3)/2), int(($2+$4)/2)}'
}
tap() { read -r x y <<<"$(centre "$1")"; adb shell input tap "$x" "$y"; sleep 1; }
expect() { ui | grep -qF " text=\"$1\"" || { echo "missing on screen: $1"; exit 1; }; }

expect '$2,063.32'
tap '+'
tap 1; tap 2; tap 5
adb exec-out screencap -p > "$out/sheet.png"
tap Save
sleep 2
expect 'New expense'
expect '$2,064.57'
read -r _ y <<<"$(centre 'New expense')"
adb shell input swipe 1000 "$y" 50 "$y" 300
sleep 3
expect '$2,063.32'
adb shell cmd uimode night yes
sleep 3
adb exec-out screencap -p > "$out/dark.png"

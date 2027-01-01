#!/usr/bin/env bash
# Builds for the iOS simulator, launches, waits for the list and saves screenshots.
# This checks behaviour only. Simulator timings are not performance numbers.
set -euo pipefail
out=${1:?output directory}
mkdir -p "$out"
flutter build ios --simulator --debug
device=$(xcrun simctl list devices available | grep -m1 -E '^ +iPhone' | grep -oE '[0-9A-F-]{36}')
xcrun simctl boot "$device"
xcrun simctl bootstatus "$device" -b
xcrun simctl install "$device" build/ios/iphonesimulator/Runner.app
xcrun simctl launch "$device" com.example.pocket.flutter
ready() {
    xcrun simctl spawn "$device" log show --last 5m --predicate 'eventMessage CONTAINS "POCKET_READY"' |
        grep -q 'list drawn'
}
for _ in $(seq 30); do
    ready && break
    sleep 2
done
ready
sleep 3
xcrun simctl io "$device" screenshot "$out/light.png"
xcrun simctl ui "$device" appearance dark
sleep 3
xcrun simctl io "$device" screenshot "$out/dark.png"

#!/usr/bin/env bash
# Launches the simulator build, drives it with Maestro and saves screenshots. Not a timing run.
set -uo pipefail
cd "$(dirname "$0")"
mkdir -p shots
id=$(xcrun simctl list devices available | grep -m1 -E '^ +iPhone 1[67] \(' | grep -oE '[0-9A-F-]{36}')
xcrun simctl boot "$id"
xcrun simctl bootstatus "$id" -b
xcrun simctl list devices booted
xcrun simctl install "$id" build/sim/Pocket.app
# A plain launch first, so a crash or a missing log line shows even if Maestro can't run.
xcrun simctl launch --console-pty "$id" com.example.pocket.blood > shots/console.txt 2>&1 &
launcher=$!
sleep 20
xcrun simctl io "$id" screenshot shots/0-plain-launch.png
xcrun simctl terminate "$id" com.example.pocket.blood
kill "$launcher" 2>/dev/null
cat shots/console.txt
(cd shots && "$HOME/.maestro/bin/maestro" --device "$id" test ../flow.yaml)
drive=$?
# Maestro may save takeScreenshot files next to the flow or in its own folder.
find . "$HOME/.maestro" -name '[1-7]-*.png' -not -path './shots/*' -exec cp {} shots/ \;
ls shots
xcrun simctl ui "$id" appearance dark
xcrun simctl terminate "$id" com.example.pocket.blood
xcrun simctl launch "$id" com.example.pocket.blood
sleep 10
xcrun simctl io "$id" screenshot shots/9-dark.png
cp ~/Library/Logs/DiagnosticReports/Pocket*.ips shots/ 2>/dev/null && head -c 6000 shots/Pocket*.ips
grep -q POCKET_READY shots/console.txt && exit $drive
echo "POCKET_READY missing"
exit 1

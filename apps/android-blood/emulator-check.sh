#!/bin/sh
# Launches the APK on the CI emulator, drives it and saves screenshots. Not a timing run.
mkdir -p shots
shot() { sleep 6; adb exec-out screencap -p > "shots/$1.png"; }
launch() { adb shell am force-stop com.example.pocket.blood; adb shell am start -W -n com.example.pocket.blood/.MainActivity; sleep 15; }
adb install pocket-blood.apk
adb logcat -c
launch
shot 1-launch
adb shell input swipe 540 1900 540 700 600
shot 2-scrolled
launch
adb shell input tap 954 2211
adb shell sleep 3
adb shell input tap 215 1602
adb shell input tap 540 1602
adb shell input tap 540 1750
shot 3-sheet
adb shell input tap 540 2217
shot 4-saved
adb shell input swipe 950 1050 150 1050 600
shot 5-deleted
launch
shot 6-relaunched
adb shell input swipe 150 210 150 210 1200
shot 7-ten-thousand
for i in 1 2 3 4 5; do adb shell input swipe 540 1900 540 500 150; done
shot 8-flung
adb shell cmd uimode night yes
launch
shot 9-dark
adb shell input tap 954 2211
adb shell sleep 3
adb shell input keyevent 4
shot 10-back-closed-sheet
adb logcat -d > shots/logcat.txt
grep -E "Pocket *:|BloodAndroid|AndroidRuntime|FATAL|DEBUG   :" shots/logcat.txt | tail -40 || true

#!/usr/bin/env bash
# Builds Pocket.app for the simulator and for devices (unsigned). Needs: macOS, Xcode, blood, git.
set -euo pipefail
cd "$(dirname "$0")"
VERSION=${BLOOD_VERSION:-0.0.30}

# Blood's UIKit host ships as source inside the Blood repository.
src=build/blood-src
[ -d "$src" ] || git clone --depth 1 --branch "v$VERSION" https://github.com/anomalyco/blood "$src"
git -C "$src" checkout -q .
git -C "$src" apply "$PWD/host/blood-ios.patch"
ui=$src/pkg/ui
# The app logic is the same package the Android version tests.
rm -rf core && cp -R ../android-blood/core core
blood pkg lock
(cd core && blood test)

build() { # $1 output dir, $2 blood target, $3 clang target, $4 sdk
    local out=build/$1 app=build/$1/Pocket.app
    rm -rf "$out" && mkdir -p "$app" "$out/gen"
    blood build pocket.main --emit staticlib --target "$2" --emit-header "$out/gen/BloodApp.h" -o "$out/libpocket.a"
    local cc=(xcrun --sdk "$4" clang -std=c23 -fobjc-arc -Os -target "$3" -I "$ui" -I "$ui/ios" -I "$ui/mac")
    "${cc[@]}" -c "$ui/mac/metal_mac.m" -o "$out/metal.o"
    "${cc[@]}" -c "$ui/ios/BloodViewController.m" -o "$out/controller.o"
    "${cc[@]}" -I "$out/gen" -c host/main.m -o "$out/main.o"
    "${cc[@]}" "$out/main.o" "$out/controller.o" "$out/metal.o" "$out/libpocket.a" -Wl,-dead_strip \
        -framework UIKit -framework Foundation -framework Metal -framework QuartzCore \
        -framework CoreText -framework CoreGraphics -framework ImageIO -framework UniformTypeIdentifiers \
        -framework CoreVideo -framework IOSurface -o "$app/Pocket"
    cp Info.plist "$app/"
    plutil -convert binary1 "$app/Info.plist"
}

build sim ios-sim-arm64 arm64-apple-ios17.4-simulator iphonesimulator
codesign -f -s - build/sim/Pocket.app
build device ios-arm64 arm64-apple-ios17.4 iphoneos
app=build/device/Pocket.app
xcrun strip -S -x "$app/Pocket"
rm -rf build/ipa && mkdir -p build/ipa/Payload
cp -R "$app" build/ipa/Payload/
(cd build/ipa && zip -qr -9 ../pocket-blood-unsigned.ipa Payload)
{
    echo '### Blood iOS sizes (unsigned, arm64 only, before App Store processing)'
    echo "Executable: $(stat -f %z "$app/Pocket") bytes"
    echo "Pocket.app files: $(find "$app" -type f -exec stat -f %z {} + | awk '{s+=$1} END {print s}') bytes"
    echo "Zipped as an IPA: $(stat -f %z build/pocket-blood-unsigned.ipa) bytes"
} | tee build/sizes.txt

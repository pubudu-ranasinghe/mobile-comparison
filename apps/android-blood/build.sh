#!/usr/bin/env bash
# Builds a signed arm64 APK. Needs: blood, clang, git, zip, keytool, ANDROID_HOME, ANDROID_NDK_HOME.
set -euo pipefail
cd "$(dirname "$0")"
VERSION=${BLOOD_VERSION:-0.0.30}
: "${ANDROID_HOME:?}" "${ANDROID_NDK_HOME:?}"

# The C host ships as source inside the Blood repository and has to be copied into the app.
src=build/blood-src
[ -d "$src" ] || git clone --depth 1 --branch "v$VERSION" https://github.com/anomalyco/blood "$src"
mkdir -p android mac
cp "$src"/pkg/ui/android/AndroidApp.h android/
cp -R "$src"/pkg/ui/android/host android/
cp "$src"/pkg/ui/{ui_host_abi.h,ui_host_abi_gen.h,ui_clips.h,ui_icons.h,ui_ime.h} .
cp "$src"/pkg/ui/mac/ui_types.h mac/

rm -rf build/apk && mkdir -p build/apk/lib/arm64-v8a
so=build/apk/lib/arm64-v8a/libhello.so
blood pkg lock
blood build hello.main --emit cdylib --target android-arm64 -o "$so"
"$ANDROID_NDK_HOME"/toolchains/llvm/prebuilt/linux-x86_64/bin/llvm-strip --strip-unneeded "$so"

bt=$(ls -d "$ANDROID_HOME"/build-tools/* | sort -V | tail -1)
jar=$(ls -d "$ANDROID_HOME"/platforms/android-* | sort -V | tail -1)/android.jar
"$bt"/aapt2 link -o build/unaligned.apk --manifest AndroidManifest.xml -I "$jar" \
    --min-sdk-version 28 --target-sdk-version 35
(cd build/apk && zip -q -0 -r ../unaligned.apk lib)
"$bt"/zipalign -f -P 16 4 build/unaligned.apk build/aligned.apk
[ -f build/debug.keystore ] || keytool -genkeypair -keystore build/debug.keystore -storepass android \
    -keypass android -alias debug -keyalg RSA -validity 10000 -dname CN=debug
"$bt"/apksigner sign --ks build/debug.keystore --ks-pass pass:android \
    --out build/pocket-blood.apk build/aligned.apk
ls -l "$so" build/pocket-blood.apk

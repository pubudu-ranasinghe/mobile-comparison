# Pocket in React Native

React Native 0.89.1 (new architecture, Hermes), React 19.3, TypeScript. Follows
[the shared spec](../../design/pocket-spec.md).

## Build

Node 22 or later. From this folder:

    npm ci
    npm test                                  # seed data matches the spec's check values
    cd android && ./gradlew assembleRelease   # Android SDK 37, NDK 28.2, JDK 17 or later
    cd ios && pod install                     # then build the Pocket scheme in Xcode

GitHub Actions (`.github/workflows/react-native.yml`) builds both and writes the sizes to
the run summary. The Android release is signed with the template's debug key, and the iOS
build is unsigned, so sign it in Xcode to put it on a phone.

## Libraries

- `react-native-reanimated` and `react-native-worklets`: springs on the UI thread.
- `react-native-gesture-handler`: swipe to delete.
- `@shopify/flash-list`: recycling list.
- `react-native-safe-area-context`.

## Hand-built

A small native module (`NativePocket`, in Kotlin and Objective-C++) for the atomic file
write, the `POCKET_READY` log and `reportFullyDrawn()`. The chart, sheet, keypad and swipe
row are written in TypeScript.

## Sizes

| build | download size | APK |
|---|---|---|
| Android arm64, release with R8 | 8.0 MB (`bundletool get-size total`) | 22.3 MB, 8.1 MB gzipped |
| iOS arm64, unsigned (Xcode 26.6) | 6.3 MB zipped IPA, not App Store thinned | 18.2 MiB app bundle |

## Not checked yet

Run on a software emulator (Android): launch, seed data, add and delete. Not checked:
scrolling, the 10,000 row reseed, animation smoothness, dark mode and anything on iOS
beyond the build.

## Gaps from the spec

- The slide-up after a delete uses `LayoutAnimation` (what FlashList supports), which takes
  the damping ratio of 0.8 but not the stiffness of 300.
- `pocket.json` is serialized on the JavaScript thread and written on a background thread.
- The system dark/light launch background on iOS is plain white or black, not the app's
  background color.

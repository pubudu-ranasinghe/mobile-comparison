# Pocket, Blood, Android

Blood 0.0.30, using its own UI library (`ui`) in its Java host, `BloodView`. arm64, minSdk 28.

**Status:** built by `.github/workflows/android-blood.yml`. On an x86_64 emulator with arm64
translation the list, chart, add sheet, save, swipe to delete, Back, scrolling and flinging,
persistence across relaunch, long-press reseed and dark mode work. Not yet run on a phone.

## Build

The `android-blood` workflow, or `ANDROID_HOME=... ANDROID_NDK_HOME=... ./build.sh` on Linux
x86-64 with Blood 0.0.30. `build.sh` first runs the tests for the seed data and formatting.
The workflow publishes emulator screenshots to the `android-blood-shots` branch.

## Sizes

From CI, 2027-01-01.

| measure | bytes |
|---|---|
| signed release APK | 1,552,901 |
| download size (signed APK, `gzip -9`) | 830,938 |
| `libpocket.so`, stripped | 1,398,600 |

The native Kotlin download figure comes from `bundletool`, not gzip, so the two are not yet
like for like. Installed size, start time, memory and scrolling need a physical phone.

## Hand-built

- APK manifest, packaging and signing (`build.sh`); Blood builds only the `.so`.
- Copying Blood's C host and Java view out of its repository into the app.
- The four exported functions the host calls, and a Java Activity that passes in the files
  directory, local date and time, and theme.
- File reading and writing through libc: an exported function could not use `std.sys.Fs`.
- List scrolling from the raw host event: an `on_input` wheel handler never moved the list.
- The bottom sheet, swipe to delete, keypad, long press and press-to-scale.

## Gaps from the spec

- A new row does not fade in, and rows below a deleted one jump up instead of sliding.
- `reportFullyDrawn()` is not called. `POCKET_READY` is logged.
- The long-press reseed was seen to replace the data; the 10,000 row count was not checked.
- Screen reader support is not wired up.

# Pocket, Blood, Android

Status: a minimal "tap counter" only. Not yet run on a device.

Build: `ANDROID_HOME=... ANDROID_NDK_HOME=... ./build.sh` on Linux x86-64 with Blood 0.0.30,
or the workflow in `.github/workflows/android-blood.yml`.

Hand-built so far: APK manifest, packaging and signing (`build.sh`), copying Blood's C host
into the app, and the four exported functions the host calls.

Gaps from the shared spec: everything beyond the tap counter. The zero-Java NativeActivity
host used here may not be enough for Pocket; Blood's Java `BloodView` is the fuller option.

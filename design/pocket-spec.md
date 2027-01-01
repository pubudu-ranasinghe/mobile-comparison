# Pocket: shared spec for the framework comparison (v1)

Pocket is a small expense tracker. Every build (Kotlin, Swift, Kotlin Multiplatform,
Blood, Flutter, React Native) must look and behave the same. The native Kotlin app in
`apps/android-kotlin/` is the reference. If a framework can't do something here, note the
gap in that app's README instead of quietly changing the design.

It exercises: a 1,000 to 10,000 row list (scrolling), custom drawing (chart), spring
animation and gestures (polish), and reading and writing a local file (startup).
It needs no network, no images, no bundled fonts and no system keyboard.

## 1. Screen

One portrait screen plus a bottom sheet. Units are dp (Android) or pt (iOS). Content is
edge to edge and respects safe areas. Side margin 20. Use the system font.

Top to bottom, all in one scroll view (the header scrolls away with the list):

1. Title `Pocket`, 28 bold. 16 below the safe area.
2. `Last 7 days`, 13 secondary. Below it the total, 40 bold.
3. Chart, 96 high plus labels: 7 bars for the days from 6 days ago to today, equal width,
   8 apart, corner radius 6. Height = day total / largest day total * 96, minimum 4.
   Today's bar uses `accent`, the others `barIdle`. Under each bar the weekday initial
   (M T W T F S S), 11 secondary.
4. The entries, newest first, grouped by day. Group header 13 semibold secondary:
   `Today`, `Yesterday`, else like `Mon 28 Dec`. 24 above, 8 below.
5. Row, 64 high: circle 40 across in the category color with the category's first letter
   (17 bold white); 12 gap; note (16) over `Category · HH:MM` (13 secondary); amount on the
   right (16 semibold, tabular digits if available). Rows must be virtualized/recycled
   where the framework has that.

Floating button: 56 circle, `accent`, white `+`, 20 from the right and bottom safe edges.
The list has 96 of bottom padding so the last row clears it.

## 2. Add sheet

Opens from `+`. A scrim (black 40%) and a sheet from the bottom, top corners 28,
background `surface`, padding 20. Tapping the scrim or system back closes it.

1. Amount, 48 bold, centered, starts at `$0.00`.
2. 6 category chips in 2 rows of 3, 40 high, 8 apart, fully rounded. Selected: category
   color fill, white text. Unselected: `chip` fill. Default `Food`.
3. Keypad, 4 rows of 3, keys 56 high: `1 2 3 / 4 5 6 / 7 8 9 / 00 0 ⌫`. Keys are 24
   medium, no background until pressed (`chip` while pressed). Digits shift in as cents
   (typing 1, 2, 5 gives `$1.25`). Maximum `$99,999.99`; ignore keys beyond it.
4. `Save`, full width, 52 high, radius 16, `accent`. Disabled (40% opacity) at $0.00.

Save adds the entry dated today at the current time, with note `New expense`, closes the
sheet, scrolls to top, and saves the file.

## 3. Delete

Swipe a row left. A red (`danger`) background with `Delete` shows behind it. Past 40% of
the row width, release deletes: the row slides out and the rows below close up. Otherwise
it springs back.

## 4. Motion

One spring everywhere: stiffness 300, damping ratio 0.8, mass 1.

- Sheet slides up and down (scrim fades with it).
- Chart bars grow from 0 on launch and move to new heights after add or delete.
- The 7-day total counts to its new value.
- `+` scales to 0.92 while pressed.
- A new row fades in; a deleted row's neighbors slide up.

## 5. Colors (follow the system light/dark setting)

| token | light | dark |
|---|---|---|
| background | #F7F6F3 | #101012 |
| surface | #FFFFFF | #1C1C1F |
| text | #161618 | #F4F4F5 |
| secondary | #6E6E76 | #9A9AA3 |
| chip | #ECEAE5 | #2A2A2F |
| barIdle | #D9D6CF | #3A3A41 |
| accent | #4F5DFF | #7C86FF |
| danger | #E5484D | #F2555A |

Category colors (both themes), in this order, with their notes:

| # | category | color | notes 0, 1, 2 |
|---|---|---|---|
| 0 | Food | #E8833A | Lunch, Groceries, Coffee |
| 1 | Transport | #3B82C4 | Train ticket, Fuel, Taxi |
| 2 | Shopping | #B45BC9 | Clothes, Books, Gift |
| 3 | Home | #2F9E6E | Supplies, Electricity, Internet |
| 4 | Fun | #D9507A | Cinema, Concert, Games |
| 5 | Health | #1F9EA8 | Pharmacy, Gym, Dentist |

Amounts are always `$` with comma thousands and two decimals, whatever the locale.

## 6. Data

File `pocket.json` in the app's private storage:

    {"version":1,"entries":[{"id":1,"cents":1590,"cat":5,"note":"Lunch","date":"2027-01-01","minute":1320}]}

`date` is the local date, `minute` is minutes after midnight. Sort newest first by date,
then minute, then id. If the file is missing or unreadable, seed it. Write the whole file
after each change, off the main thread, atomically (temp file then rename).

### Seed data (must be identical in every build)

32-bit unsigned xorshift, state starts at 2027:

    next(): x ^= x << 13; x ^= x >> 17 (logical); x ^= x << 5; return x   // all mod 2^32

For i = 0 to N-1, draw three values in this order:

    cat   = next() % 6
    cents = 100 + next() % 4900
    note  = notes[cat][next() % 3]
    id = i + 1
    date = today - (i / 12) days        // integer division
    minute = 1320 - (i % 12) * 75       // 22:00 down to 08:15

N is 1,000. A long press on the title `Pocket` reseeds with 10,000 (press again for 1,000)
and replaces the file. This is the stress test.

Check values for a fresh seed: 7-day total `$2,063.32`; today `$343.59`; bars oldest to
newest in cents 23385, 36022, 31904, 26429, 29774, 24459, 34359; total of all 1,000 is
2512248 cents, of all 10,000 is 25456973 cents. The first entry has cents 1590, cat 5.

## 7. Measuring (the same way for every build)

Build: release, optimizer and dead-code stripping on, arm64 only, no debug symbols, no
dependencies the app doesn't need. Record tool and framework versions.

Devices: one physical Android phone for all Android builds and one physical iPhone for all
iOS builds. Same OS settings, charged, 60 Hz and 120 Hz noted. **Emulator and simulator
timings are never reported as performance.**

| metric | Android | iOS |
|---|---|---|
| download size | `bundletool get-size total` for arm64 (or the signed arm64 APK, gzip) | thinned IPA from the App Thinning size report |
| installed size | package size in Settings, after first launch, minus data | same |
| cold start | `am force-stop`, then `am start -W`: `TotalTime`, and the `Fully drawn` log line | Instruments App Launch, or `XCTApplicationLaunchMetric` |
| first content, cross-check | 60 fps screen recording, frames from tap to list visible | same |
| memory | `dumpsys meminfo` total PSS, 10 s after launch and after the scroll script | Instruments footprint, same points |
| scrolling | Perfetto FrameTimeline: % janky frames, p95 frame time | Instruments Animation Hitches |

Take the median of 10 runs for start time (after one discarded first run that seeds the
file), 5 for the rest. Scroll script on Android: 10 swipes `input swipe 540 1800 540 400 200`
with 500 ms pauses (scale the coordinates to the screen), with 1,000 and 10,000 rows.

Each app, once the first frame with the list is on screen, logs `POCKET_READY` and, on
Android where the framework allows it, calls `reportFullyDrawn()`.

Also record, by hand: lines of code, clean build time on the same machine, and what had to
be hand-built.

## 8. Repository layout

- App id `com.example.pocket.<tech>` (`kotlin`, `swift`, `kmp`, `blood`, `flutter`, `rn`)
- Code in `apps/<platform>-<tech>/` in the repository, each with a README: how to build,
  versions, sizes measured, gaps from this spec.
- CI: one workflow per app, `.github/workflows/<platform>-<tech>.yml`, limited to that app's paths.
- Android: minSdk 28 (Blood's floor). iOS: minimum 17.4 (Blood's floor).

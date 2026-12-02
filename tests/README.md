# Tests

Automated checks for this SDDM theme. SDDM themes are QML that runs inside the
SDDM greeter, which injects globals the components depend on (`config`, `sddm`,
`root`, `userModel`, `sessionModel`, `keyboard`, `textConstants`). None of those
exist in a plain QML process, so the tests are organised in three layers by how
much of that environment they need.

## Run

```bash
bash tests/run.sh        # all three layers; nonzero exit if any fails
```

Individually:

```bash
bash tests/lint.sh       # Layer 3 — static analysis
bash tests/smoke.sh      # Layer 2 — headless component load
/usr/lib/qt6/bin/qmltestrunner -input tests/tst_clocklogic.qml   # Layer 1
/usr/lib/qt6/bin/qmltestrunner -input tests/tst_romanclock.qml   # Layer 1
```

Requires Qt 6 (`qmllint`, `qmltestrunner`, `qml` — Arch: the real ones live in
`/usr/lib/qt6/bin`), plus the modules the theme imports: `qt6-declarative`,
`qt6-5compat`, `qt6-virtualkeyboard`, `qt6-multimedia`, and `sddm` (for the
`SddmComponents` QML module). Everything runs headless (`QT_QPA_PLATFORM=offscreen`).

## Layers

**Layer 1 — unit tests** (`tst_clocklogic.qml`, `tst_romanclock.qml`), the real
correctness net, SDDM-independent.
- `tst_clocklogic.qml` tests `Components/clocklogic.js` directly: hand rotations,
  the roman-numeral table, and numeral placement geometry. Pure functions, no mocks.
- `tst_romanclock.qml` instantiates `RomanClock` under a mock `root`/`config` and
  asserts it builds, the time fields are in range, and — as a regression for the
  "invisible black clock" bug — that its colors resolve from `config`, not black.

**Layer 2 — load smoke** (`smoke.sh` + `mocks/Harness.qml`). `Harness.qml` supplies
the injected globals and instantiates the real components (`LoginForm` transitively
covers `RomanClock`, `Input`, `SystemButtons`, `SessionButton`,
`VirtualKeyboardButton`; `VirtualKeyboard` is loaded too). `qml` exits nonzero if any
component fails to construct, so this catches structural breakage — a renamed or
missing type, a broken import, an invalid property assignment. It does **not** catch
a wrong `config` key (a missing key reads as `undefined`, not an error); that is
Layer 1's and code review's job.

**Layer 3 — static lint** (`lint.sh`). Runs Qt6 `qmllint` over `Main.qml` and
`Components/*.qml`. `[unqualified]` is disabled (the SDDM-injected globals are
unresolvable by design); the gate **fails** on syntax errors and unresolved
imports/types. `[missing-property]` stays a non-failing warning because qmllint has
two known false positives here (`VirtualKeyboardButton`'s `parent.visualFocus` and
`VirtualKeyboard`'s `Qt.inputMethod.visible`), both valid at runtime.

## Mocks

`mocks/mockconfig.js` mirrors `theme.conf` as a plain JS object. It must be JS, not a
QML `QtObject`: config keys are uppercase-initial (`ScreenWidth`, ...), and a
QML-declared property name cannot begin with an uppercase letter — SDDM's real
`config` is a C++ object, which has no such limit. Keep it in sync with `theme.conf`
when keys are added. `mocks/Harness.qml` holds the other mocks (`sddm`, models,
`keyboard`, `textConstants`, `virtualKeyboard`).

## What is NOT covered

These layers prove the components parse, construct, and compute correctly. They do
not render the greeter or exercise real login/session/power actions. Full visual and
behavioural verification still needs a real system, e.g.:

```bash
sddm-greeter-qt6 --test-mode --theme /path/to/simple_sddm_2_roman
```

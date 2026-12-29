#!/usr/bin/env bash
# Layer 2 — headless load smoke test.
#
# Loads mocks/Harness.qml, which provides the SDDM-injected globals and
# instantiates the real components (LoginForm transitively covers RomanClock,
# Input, SystemButtons, SessionButton, VirtualKeyboardButton; RomanClock and
# VirtualKeyboard are also loaded directly). The `qml` tool exits nonzero if any
# component fails to construct (missing type, bad import, invalid assignment),
# so the exit code is the pass/fail signal. On failure the Qt error text is
# printed (forced on via lib.sh).
#
# Note: this catches STRUCTURAL breakage. It cannot catch a wrong config key
# (reading a missing JS-object key yields undefined, not an error) — that class
# is covered by the unit tests and by reading the diff.

source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

write_mockconfig
harness="$TESTS_DIR/mocks/Harness.qml"
echo "== smoke: loading $harness =="

status=0
out="$(qt6 qml "$harness" 2>&1 | strip_locale_noise)" || status=$?

if [ $status -eq 0 ]; then
    echo "smoke: OK (all components constructed)"
    exit 0
else
    echo "smoke: FAILED (exit $status)"
    printf '%s\n' "$out" | indent
    exit 1
fi

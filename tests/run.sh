#!/usr/bin/env bash
# One-command test entry point: runs all three layers and reports a summary.
# Exits nonzero if any layer fails.
#
#   bash tests/run.sh

source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

fail=0
run_layer() {
    local name="$1"; shift
    echo
    echo "########## $name ##########"
    if "$@"; then
        echo ">> $name: PASS"
    else
        echo ">> $name: FAIL"
        fail=1
    fi
}

# Layer 1 — pure-logic + component unit tests (QtTest / qmltestrunner).
unit_tests() {
    local rc=0
    for t in "$TESTS_DIR"/tst_*.qml; do
        echo "-- qmltestrunner $(basename "$t")"
        qt6 qmltestrunner -input "$t" 2>&1 | strip_locale_noise
        [ "${PIPESTATUS[0]}" -eq 0 ] || rc=1
    done
    return $rc
}

run_layer "Layer 3: static lint"   bash "$TESTS_DIR/lint.sh"
run_layer "Layer 2: load smoke"    bash "$TESTS_DIR/smoke.sh"
run_layer "Layer 1: unit tests"    unit_tests

echo
if [ $fail -eq 0 ]; then
    echo "========== ALL GREEN =========="
else
    echo "========== FAILURES ABOVE =========="
fi
exit $fail

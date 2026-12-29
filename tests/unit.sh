#!/usr/bin/env bash
# Layer 1 — pure-logic + component unit tests (QtTest / qmltestrunner).

source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
write_mockconfig

rc=0
for t in "$TESTS_DIR"/tst_*.qml; do
    echo "-- qmltestrunner $(basename "$t")"
    qt6 qmltestrunner -input "$t" 2>&1 | strip_locale_noise || rc=1
done
exit $rc

#!/usr/bin/env bash
# Shared helpers for the test scripts: locate the Qt6 tools and the repo root.
# Sourced by lint.sh / smoke.sh / run.sh.

set -euo pipefail

TESTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$TESTS_DIR/.." && pwd)"

# Prefer the real Qt6 tools (Arch installs qmllint 6.x under /usr/lib/qt6/bin;
# a legacy qmllint 1.0 may shadow it in /usr/bin).
QT6BIN=""
for d in /usr/lib/qt6/bin /usr/lib/qt/bin; do
    if [ -x "$d/qmllint" ]; then
        QT6BIN="$d"; break
    fi
done

qt6() {
    local tool="$1"; shift
    if [ -n "$QT6BIN" ] && [ -x "$QT6BIN/$tool" ]; then
        "$QT6BIN/$tool" "$@"
    elif command -v "${tool}6" >/dev/null 2>&1; then
        "${tool}6" "$@"
    else
        "$tool" "$@"
    fi
}

QML_IMPORT_PATH_DIR="/usr/lib/qt6/qml"
[ -d "$QML_IMPORT_PATH_DIR" ] || QML_IMPORT_PATH_DIR="/usr/lib/qt/qml"

indent() {
    sed 's/^/      /'
}

# Mock of the `config` object SDDM injects, generated so it cannot drift from
# theme.conf. A JS object, because QML property names cannot start uppercase.
write_mockconfig() {
    local out="$TESTS_DIR/mocks/mockconfig.js"
    {
        echo "// Generated from theme/theme.conf by tests/lib.sh."
        echo ".pragma library"
        echo "var values = {"
        sed -nE 's/^([A-Za-z]+)=(".*")$/    "\1": \2,/p' "$REPO_DIR/theme/theme.conf"
        echo "};"
    } >"$out.$$"
    mv "$out.$$" "$out"
}

# Headless + make Qt actually print QML errors (some sandboxes hide stderr unless
# forced), and avoid the noisy non-UTF-8 locale notice.
export QT_QPA_PLATFORM=offscreen
export QT_FORCE_STDERR_LOGGING=1
export QT_ASSUME_STDERR_HAS_CONSOLE=1
export LC_ALL=C.UTF-8

# Drop the benign locale-switch banner Qt prints on a C locale.
strip_locale_noise() {
    grep -viE "character encoding|depends on a UTF-8 locale|reconfigure your locale|locale\(1\) manual" || true
}

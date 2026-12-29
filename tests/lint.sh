#!/usr/bin/env bash
# Layer 3 — static analysis: qmllint, theme.conf, shell scripts and workflows.
#
# The theme's components reference SDDM-injected globals (config, sddm, root, ...)
# that qmllint cannot resolve, so [unqualified] is disabled; a few other categories
# are stylistic for the QML dialect in use. The gate FAILS on genuine structural
# breakage: syntax errors and unresolved imports/types. [missing-property] is left
# as a (non-failing) warning because qmllint reports two known false positives here
# (VirtualKeyboardButton's `parent.visualFocus` and VirtualKeyboard's
# `Qt.inputMethod.visible`), both valid at runtime.

source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
cd "$REPO_DIR"

files=(theme/Main.qml theme/Components/*.qml theme/Components/*.js)

# Noise to silence, and real-breakage categories promoted to hard errors.
flags=(
    -I "$QML_IMPORT_PATH_DIR"
    --unqualified disable
    --unused-imports disable
    --import error
    --unresolved-type error
    --missing-type error
)

rc=0
echo "== qmllint (Qt6) =="
for f in "${files[@]}"; do
    # `|| status=$?` keeps `set -e` from aborting on a failing file, so every
    # file is reported. pipefail makes the pipeline carry qmllint's exit code.
    status=0
    out="$(qt6 qmllint "${flags[@]}" "$f" 2>&1 | strip_locale_noise)" || status=$?
    if [ $status -ne 0 ]; then
        echo "FAIL  $f"
        printf '%s\n' "$out" | indent
        rc=1
    elif [ -n "$out" ]; then
        echo "warn  $f (non-fatal)"
    else
        echo "ok    $f"
    fi
done

echo "== theme.conf =="
bash "$TESTS_DIR/config.sh" || rc=1

# Optional on a developer machine, mandatory in CI.
lint_with() {
    local tool="$1"
    if command -v "$tool" >/dev/null 2>&1; then
        echo "== $tool =="
        "$@" || rc=1
    elif [ -n "${CI:-}" ]; then
        echo "FAIL  $tool is not installed"
        rc=1
    else
        echo "skip  $tool is not installed"
    fi
}
scripts=(scripts/*.sh tests/*.sh)
lint_with shellcheck -x -P SCRIPTDIR "${scripts[@]}"
lint_with shfmt -d -i 4 -ci "${scripts[@]}"
lint_with actionlint .github/workflows/*.yml

if [ $rc -eq 0 ]; then
    echo "lint: OK"
else
    echo "lint: FAILED"
fi
exit $rc

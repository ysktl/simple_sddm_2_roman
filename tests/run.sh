#!/usr/bin/env bash
# One-command test entry point. Runs all layers at the same time and exits
# nonzero if any of them fails.
#
#   bash tests/run.sh

source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

layers=(lint smoke unit install render)
logs="$(mktemp -d)"
trap 'rm -rf "$logs"' EXIT

pids=()
for layer in "${layers[@]}"; do
    bash "$TESTS_DIR/$layer.sh" >"$logs/$layer" 2>&1 &
    pids+=($!)
done

fail=0
for i in "${!layers[@]}"; do
    result=PASS
    wait "${pids[$i]}" || result=FAIL
    [ "$result" = PASS ] || fail=1
    printf '\n########## %s ##########\n' "${layers[$i]}"
    cat "$logs/${layers[$i]}"
    echo ">> ${layers[$i]}: $result"
done

echo
if [ $fail -eq 0 ]; then
    echo "========== ALL GREEN =========="
else
    echo "========== FAILURES ABOVE =========="
fi
exit $fail

#!/usr/bin/env bash
# Loads the theme in the real greeter on a virtual X server. Fails on QML errors
# and when no colors were derived from the background.
#
#   bash tests/render.sh [THEME_DIR]    log and screenshot go to tests/out/

source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

export THEME="${1:-$REPO_DIR/theme}" OUT="$TESTS_DIR/out"
mkdir -p "$OUT"
rm -f "$OUT/greeter.log" "$OUT/greeter.png"

# Never attach to the session of the user who runs the tests.
unset WAYLAND_DISPLAY
export QT_QPA_PLATFORM=xcb

# shellcheck disable=SC2016 # expanded by the inner shell
xvfb-run -a -s "-screen 0 1280x1024x24" bash -c '
    sddm-greeter-qt6 --test-mode --theme "$THEME" >"$OUT/greeter.log" 2>&1 &
    pid=$!
    for _ in $(seq 100); do
        grep -q "Adaptive colors:" "$OUT/greeter.log" && break
        kill -0 $pid 2>/dev/null || break
        sleep 0.2
    done
    sleep 1
    if command -v ffmpeg >/dev/null; then
        ffmpeg -nostdin -v error -y -f x11grab -video_size 1280x1024 -i "$DISPLAY" -frames:v 1 "$OUT/greeter.png"
    fi
    # A broken theme can leave the greeter deaf to SIGTERM.
    kill -KILL $pid 2>/dev/null
    wait $pid 2>/dev/null
    true
'

rc=0
if grep -E '\.(qml|js):[0-9]+|is not installed|Error Reading' "$OUT/greeter.log"; then
    echo "render: the greeter reported QML problems"
    rc=1
fi
if ! grep -o 'Adaptive colors: [a-z]* scrim [0-9.]*' "$OUT/greeter.log"; then
    echo "render: no colors were derived from the background"
    sed 's/^/      /' "$OUT/greeter.log"
    rc=1
fi
exit $rc

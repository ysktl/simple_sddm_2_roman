#!/usr/bin/env bash
# Runs scripts/install.sh against a scratch root and checks the resulting files.
# shellcheck disable=SC2329 # functions are called through check()

source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

root="$(mktemp -d)"
trap 'rm -rf "$root"' EXIT
dest="$root/usr/share/sddm/themes/simple_sddm_2_roman"
user_conf="$dest/theme.conf.user"
drop_in="$root/etc/sddm.conf.d/zz-simple_sddm_2_roman.conf"
rc=0

run() { "$REPO_DIR/scripts/install.sh" --root "$root" "$@" >"$root/log" 2>&1; }
check() {
    local name="$1"
    shift
    if "$@"; then
        echo "ok    $name"
    else
        echo "FAIL  $name"
        sed 's/^/      /' "$root/log"
        rc=1
    fi
}
fails() { ! "$@"; }
has() { grep -qxF -- "$2" "$1"; }

# A manual installation of the previous version, selected in /etc/sddm.conf.
mkdir -p "$dest/Backgrounds" "$root/etc"
echo wallpaper >"$dest/Backgrounds/default"
touch "$dest/obsolete.qml"
printf '[Theme]\nCurrent=breeze\n\n[Users]\nCurrent=untouched\n' >"$root/etc/sddm.conf"

check "installs over an old version" run
check "ships every theme file" diff -r "$REPO_DIR/theme" "$dest" -x default
check "removes obsolete files" test ! -e "$dest/obsolete.qml"
check "keeps the user's backgrounds" has "$dest/Backgrounds/default" wallpaper
check "writes the drop-in" has "$drop_in" "Current=simple_sddm_2_roman"
check "updates a conflicting sddm.conf" has "$root/etc/sddm.conf" "Current=simple_sddm_2_roman"
check "leaves other sections alone" has "$root/etc/sddm.conf" "Current=untouched"
check "backs up sddm.conf" has "$root/etc/sddm.conf.bak" "Current=breeze"

echo one >"$root/my wall.PNG"
check "accepts settings and a background" run -b "$root/my wall.PNG" -s FormPosition=right -s "HourFormat=hh:mm AP"
check "stores the background" has "$dest/Backgrounds/custom.PNG" one
check "points to the background" has "$user_conf" 'Background="Backgrounds/custom.PNG"'
check "stores values with spaces" has "$user_conf" 'HourFormat="hh:mm AP"'

cp "$user_conf" "$root/before"
check "runs again" run
check "is idempotent" cmp "$root/before" "$user_conf"
check "keeps the custom background" has "$dest/Backgrounds/custom.PNG" one

check "selects a bundled background" run -b samurai-tux-HD-1280x720.jpg
check "points to the bundled background" has "$user_conf" 'Background="Backgrounds/samurai-tux-HD-1280x720.jpg"'

cp "$user_conf" "$root/before"
check "rejects unknown settings" fails run -s Nope=1
check "rejects quotes" fails run -s 'Locale=a"b'
check "rejects a missing background" fails run -b "$root/none.png"
check "failed runs change nothing" cmp "$root/before" "$user_conf"
check "failed runs leave no staging directory" test ! -e "$dest.new"

check "resets" run --reset --no-activate
check "drops the overrides" test ! -e "$user_conf"

check "uninstalls" run --uninstall
check "removes the theme" test ! -e "$dest"
check "removes the drop-in" test ! -e "$drop_in"
exit $rc

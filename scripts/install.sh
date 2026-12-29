#!/usr/bin/env bash
# Installs the theme for SDDM and activates it. Run with --help for usage.

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOURCE="$REPO_DIR/theme"

usage() {
    cat <<'EOF'
Usage: sudo ./scripts/install.sh [options]

Installs or updates the theme and makes it the active SDDM theme. Settings and
backgrounds from a previous installation are kept.

  -b, --background FILE   Use FILE as the background. FILE is a path, or the name
                          of an image in theme/Backgrounds.
  -s, --set KEY=VALUE     Override a setting from theme.conf. Repeatable.
      --reset             Discard the overrides of the previous installation.
      --no-activate       Install the files without changing the SDDM configuration.
      --uninstall         Remove the theme and its SDDM configuration.
      --root DIR          Install below DIR instead of / (packaging, testing).
  -h, --help              Show this help.
EOF
}

die() {
    echo "install.sh: $*" >&2
    exit 1
}

# conf_get FILE KEY: value of KEY="value"; fails if the key is absent.
conf_get() {
    awk -v key="$2" '
        index($0, key "=") == 1 {
            value = substr($0, length(key) + 2)
            gsub(/^"|"$/, "", value)
            print value
            found = 1
            exit
        }
        END { exit !found }' "$1"
}

declare -A overrides=()

set_override() {
    local key="${1%%=*}" value="${1#*=}"
    [[ "$1" == *=* ]] || die "expected KEY=VALUE, got '$1'"
    if ! [[ "$key" =~ ^[A-Za-z]+$ ]] || ! conf_get "$SOURCE/theme.conf" "$key" >/dev/null; then
        die "unknown setting '$key', see theme/theme.conf"
    fi
    [[ "$value" != *[\"\\]* && "$value" != *$'\n'* ]] ||
        die "the value of $key must not contain quotes, backslashes or newlines"
    overrides[$key]="$value"
}

# Loads the previous overrides, dropping keys that this version no longer has.
load_overrides() {
    local key
    while IFS= read -r key; do
        if conf_get "$SOURCE/theme.conf" "$key" >/dev/null; then
            overrides[$key]="$(conf_get "$1" "$key")"
        else
            echo "Dropped the setting $key, which no longer exists."
        fi
    done < <(sed -nE 's/^([A-Za-z]+)=.*/\1/p' "$1")
}

# ini_value FILE SECTION KEY: last value of KEY in [SECTION], empty if unset.
ini_value() {
    [ -f "$1" ] || return 0
    awk -v section="[$2]" -v key="$3" '
        /^[ \t]*\[/ { gsub(/[ \t\r]/, ""); inside = ($0 == section); next }
        inside && $0 ~ "^[ \t]*" key "[ \t]*=" { sub(/^[^=]*=[ \t]*/, ""); value = $0 }
        END { print value }' "$1"
}

# /etc/sddm.conf wins over /etc/sddm.conf.d, so a value set there has to be
# changed in place for the drop-in to have any effect.
override_main_conf() {
    local section="$1" key="$2" value="$3" current tmp
    current="$(ini_value "$main_conf" "$section" "$key")"
    [ -n "$current" ] && [ "$current" != "$value" ] || return 0
    [ -e "$main_conf.bak" ] || cp -p "$main_conf" "$main_conf.bak"
    tmp="$(mktemp)"
    awk -v section="[$section]" -v key="$key" -v value="$value" '
        /^[ \t]*\[/ { header = $0; gsub(/[ \t\r]/, "", header); inside = (header == section) }
        inside && $0 ~ "^[ \t]*" key "[ \t]*=" { $0 = key "=" value }
        { print }' "$main_conf" >"$tmp"
    cat "$tmp" >"$main_conf"
    rm -f "$tmp"
    echo "Changed $key in $main_conf from '$current' to '$value' (backup: $main_conf.bak)."
}

activate() {
    mkdir -p "$(dirname "$drop_in")"
    printf '[Theme]\nCurrent=%s\n\n[General]\nInputMethod=qtvirtualkeyboard\n' "$theme_id" >"$drop_in"
    chmod 644 "$drop_in"
    override_main_conf Theme Current "$theme_id"
    override_main_conf General InputMethod qtvirtualkeyboard
    echo "Activated $theme_id."
}

uninstall() {
    rm -rf -- "$dest"
    rm -f -- "$drop_in"
    echo "Removed $dest."
    if [ "$(ini_value "$main_conf" Theme Current)" = "$theme_id" ]; then
        echo "Note: $main_conf still selects $theme_id. Choose another theme there."
    fi
}

install_theme() {
    local stage="$dest.new" old="$dest.old" file key
    rm -rf -- "$stage" "$old"
    mkdir -p "$stage"
    cp -R "$SOURCE/." "$stage/"
    rm -f "$stage/theme.conf.user"

    if [ -d "$dest" ]; then
        # Backgrounds the user added are not part of the theme, so carry them over.
        for file in "$dest"/Backgrounds/*; do
            [ -f "$file" ] && [ ! -e "$stage/Backgrounds/${file##*/}" ] || continue
            [ "${file##*/}" = USAGE.md ] || cp "$file" "$stage/Backgrounds/"
        done
        [ "$reset" = true ] || [ ! -f "$dest/theme.conf.user" ] || load_overrides "$dest/theme.conf.user"
    fi

    if [ -n "$background" ]; then
        if [ -f "$background" ]; then
            file="${background##*/}"
            # Fixed name, so that repeated runs replace the previous background.
            rm -f "$stage"/Backgrounds/custom "$stage"/Backgrounds/custom.*
            if [[ "$file" == *.* ]]; then file="custom.${file##*.}"; else file=custom; fi
            cp "$background" "$stage/Backgrounds/$file"
        elif [[ "$background" != */* && -f "$stage/Backgrounds/$background" ]]; then
            file="$background"
        else
            rm -rf -- "$stage"
            die "background '$background' not found"
        fi
        set_override "Background=Backgrounds/$file"
    fi
    for key in "${settings[@]}"; do
        set_override "$key"
    done

    if [ ${#overrides[@]} -gt 0 ]; then
        {
            echo "[General]"
            for key in "${!overrides[@]}"; do
                printf '%s="%s"\n' "$key" "${overrides[$key]}"
            done | sort
        } >"$stage/theme.conf.user"
    fi

    chmod -R u=rwX,go=rX "$stage"
    [ ! -d "$dest" ] || mv "$dest" "$old"
    mv "$stage" "$dest"
    rm -rf -- "$old"
    echo "Installed $dest."
}

background="" reset=false action=install activation=true root=""
settings=()
while [ $# -gt 0 ]; do
    case "$1" in
        -b | --background | -s | --set | --root)
            [ $# -ge 2 ] || die "$1 needs a value"
            case "$1" in
                -b | --background) background="$2" ;;
                -s | --set) settings+=("$2") ;;
                --root) root="${2%/}" ;;
            esac
            shift
            ;;
        --reset) reset=true ;;
        --no-activate) activation=false ;;
        --uninstall) action=uninstall ;;
        -h | --help)
            usage
            exit 0
            ;;
        *) die "unknown option '$1', see --help" ;;
    esac
    shift
done

theme_id="$(conf_get "$SOURCE/metadata.desktop" Theme-Id)"
[ -n "$theme_id" ] || die "metadata.desktop has no Theme-Id"
dest="$root/usr/share/sddm/themes/$theme_id"
main_conf="$root/etc/sddm.conf"
drop_in="$root/etc/sddm.conf.d/zz-$theme_id.conf"

[ -n "$root" ] || [ "$(id -u)" -eq 0 ] || die "root is required, run it with sudo"

# Reject bad settings before anything is written.
for setting in "${settings[@]}"; do
    set_override "$setting"
done
overrides=()

if [ "$action" = uninstall ]; then
    uninstall
else
    install_theme
    [ "$activation" = false ] || activate
fi

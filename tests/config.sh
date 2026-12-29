#!/usr/bin/env bash
# Checks theme.conf and that it and the QML files agree on the settings.

source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
cd "$REPO_DIR/theme"

rc=0
fail() {
    echo "FAIL  $*"
    rc=1
}

while IFS= read -r line; do
    fail "theme.conf: malformed line: $line"
done < <(tail -n +2 theme.conf | grep -vE '^(#.*|[A-Za-z]+="[^"\\]*"|)$')
[ "$(head -n 1 theme.conf)" = "[General]" ] || fail "theme.conf: must start with [General]"

while IFS= read -r line; do
    fail "theme.conf: not a #rrggbb color: $line"
done < <(grep -E '^[A-Za-z]+Color=' theme.conf | grep -vE '="#[0-9A-Fa-f]{6}"$')

keys="$(grep -oE '^[A-Za-z]+=' theme.conf | tr -d = | sort)"
used="$(grep -ohE '\b(config|root\.colors)\.[A-Z][A-Za-z]*' Main.qml Components/*.qml | sed 's/.*\.//' | sort -u)"

for key in $(uniq -d <<<"$keys"); do fail "theme.conf: duplicate setting $key"; done
for key in $(comm -13 <(uniq <<<"$keys") <(echo "$used")); do fail "$key is used in QML but missing from theme.conf"; done
for key in $(comm -23 <(uniq <<<"$keys") <(echo "$used")); do fail "$key is in theme.conf but never used"; done

while IFS= read -r line; do
    fail "color read from config instead of root.colors: $line"
done < <(grep -nE 'config\.[A-Za-z]+Color\b' Main.qml Components/*.qml)

for key in Background BackgroundPlaceholder; do
    file="$(sed -n "s/^$key=\"\(.*\)\"/\1/p" theme.conf)"
    [ -z "$file" ] || [ -f "$file" ] || fail "theme.conf: $key does not exist: $file"
done
for key in ConfigFile MainScript Screenshot; do
    file="$(sed -n "s/^$key=//p" metadata.desktop)"
    [ -f "$file" ] || fail "metadata.desktop: $key does not exist: $file"
done

[ $rc -ne 0 ] || echo "ok    theme.conf"
exit $rc

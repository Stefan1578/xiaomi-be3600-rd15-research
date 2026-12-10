#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT HUP INT TERM
mkdir -p "$TMP/lib/wifi" "$TMP/etc/config" "$TMP/bin"
cat > "$TMP/lib/wifi/qcawifi_generate.sh" <<'STUB'
generate_wireless_config() {
  cat > "$1" <<'EOF2'
config wifi-device 'radio0'
 option country 'CH'
config wifi-device 'radio1'
 option country 'CH'
EOF2
}
STUB
cat > "$TMP/bin/uci" <<'STUB'
#!/bin/sh
printf '%s\n' "$*" >> "$UCI_LOG"
exit 0
STUB
chmod +x "$TMP/bin/uci"
sed \
  -e "s|/lib/wifi/qcawifi_generate.sh|$TMP/lib/wifi/qcawifi_generate.sh|g" \
  -e "s|/etc/config/wireless|$TMP/etc/config/wireless|g" \
  "$ROOT/overlay/etc/uci-defaults/06-wireless-defaults" > "$TMP/06-wireless-defaults"
chmod +x "$TMP/06-wireless-defaults"
export PATH="$TMP/bin:$PATH" UCI_LOG="$TMP/uci.log"
"$TMP/06-wireless-defaults"
grep -Fq -- "-q set wireless.radio0.country=IT" "$UCI_LOG"
grep -Fq -- "-q set wireless.radio1.country=IT" "$UCI_LOG"
grep -Fq -- "-q commit wireless" "$UCI_LOG"
: > "$UCI_LOG"
"$TMP/06-wireless-defaults"
[ ! -s "$UCI_LOG" ]
printf 'PASS: Italian regulatory domain set on first boot only\n'

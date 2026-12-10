#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT HUP INT TERM
mkdir -p "$TMP/lib/functions" "$TMP/usr/sbin" "$TMP/sbin" "$TMP/etc/config" "$TMP/bin"
cp "$ROOT/overlay/lib/functions/rd15-mac.sh" "$TMP/lib/functions/rd15-mac.sh"
for f in network dhcp firewall wireless rd15mode; do printf '# test config %s\n' "$f" > "$TMP/etc/config/$f"; done
cat > "$TMP/bin/uci" <<'STUB'
#!/bin/sh
printf '%s\n' "$*" >> "$UCI_LOG"
if [ "${1:-}" = -q ] && [ "${2:-}" = get ]; then printf '%s\n' "${MODE_STATUS:-router}"; fi
exit 0
STUB
cat > "$TMP/sbin/getmac" <<'STUB'
#!/bin/sh
case "$1" in
  lan) printf '%s\n' "${TEST_LAN_MAC:-02:11:22:33:44:55}" ;;
  wan) printf '%s\n' "${TEST_WAN_MAC:-02:11:22:33:44:66}" ;;
  *) exit 2 ;;
esac
STUB
cat > "$TMP/sbin/reload_config" <<'STUB'
#!/bin/sh
exit 0
STUB
cat > "$TMP/bin/wifi" <<'STUB'
#!/bin/sh
exit 0
STUB
cat > "$TMP/bin/sleep" <<'STUB'
#!/bin/sh
exit 0
STUB
chmod +x "$TMP/bin/uci" "$TMP/bin/wifi" "$TMP/bin/sleep" "$TMP/sbin/getmac" "$TMP/sbin/reload_config"
sed \
  -e "s|/lib/functions/rd15-mac.sh|$TMP/lib/functions/rd15-mac.sh|g" \
  -e "s|/root/rd15-mode-backup|$TMP/backup|g" \
  -e "s|/etc/config/|$TMP/etc/config/|g" \
  -e "s|/sbin/getmac|$TMP/sbin/getmac|g" \
  -e "s|/sbin/reload_config|$TMP/sbin/reload_config|g" \
  "$ROOT/overlay/usr/sbin/rd15-mode-apply" > "$TMP/usr/sbin/rd15-mode-apply"
chmod +x "$TMP/usr/sbin/rd15-mode-apply"
export PATH="$TMP/bin:$PATH" UCI_LOG="$TMP/uci.log"

# Router mode: correct bridge members, WAN device, DHCP and distinct valid MACs.
TEST_LAN_MAC=02:11:22:33:44:55 TEST_WAN_MAC=02:11:22:33:44:66 "$TMP/usr/sbin/rd15-mode-apply" router >/dev/null
for expected in \
  '-q set network.wan.device=port4' \
  '-q set network.wan.proto=dhcp' \
  '-q add_list network.br_lan.ports=port1' \
  '-q add_list network.br_lan.ports=port2' \
  '-q add_list network.br_lan.ports=port3' \
  '-q set network.lan.macaddr=02:11:22:33:44:55' \
  '-q set network.wan.macaddr=02:11:22:33:44:66' \
  '-q set dhcp.lan.ignore=0' \
  '-q set firewall.@zone[0].network=lan' \
  '-q set firewall.@zone[1].network=wan'; do
  grep -Fq -- "$expected" "$UCI_LOG" || { echo "FAIL Router missing: $expected"; exit 1; }
done

# AP mode: all four ports bridged, LAN management via upstream DHCP, local DHCP off.
: > "$UCI_LOG"
TEST_LAN_MAC=02:11:22:33:44:55 TEST_WAN_MAC=02:11:22:33:44:66 "$TMP/usr/sbin/rd15-mode-apply" ap >/dev/null
for expected in \
  '-q add_list network.br_lan.ports=port1' \
  '-q add_list network.br_lan.ports=port2' \
  '-q add_list network.br_lan.ports=port3' \
  '-q add_list network.br_lan.ports=port4' \
  '-q set network.lan.proto=dhcp' \
  '-q delete network.wan' \
  '-q set dhcp.lan.ignore=1'; do
  grep -Fq -- "$expected" "$UCI_LOG" || { echo "FAIL AP missing: $expected"; exit 1; }
done

# Duplicate LAN/WAN MAC: WAN override must be deleted, never assigned.
: > "$UCI_LOG"
TEST_LAN_MAC=02:11:22:33:44:55 TEST_WAN_MAC=02:11:22:33:44:55 "$TMP/usr/sbin/rd15-mode-apply" router >/dev/null
grep -Fq -- '-q delete network.wan.macaddr' "$UCI_LOG"
if grep -Fq -- '-q set network.wan.macaddr=' "$UCI_LOG"; then echo 'FAIL duplicate WAN MAC was assigned'; exit 1; fi

# Invalid all-zero ART addresses: both static overrides must be deleted.
: > "$UCI_LOG"
TEST_LAN_MAC=00:00:00:00:00:00 TEST_WAN_MAC=00:00:00:00:00:00 "$TMP/usr/sbin/rd15-mode-apply" router >/dev/null
grep -Fq -- '-q delete network.lan.macaddr' "$UCI_LOG"
grep -Fq -- '-q delete network.br_lan.macaddr' "$UCI_LOG"
grep -Fq -- '-q delete network.wan.macaddr' "$UCI_LOG"

# Status path and timestamped backup creation.
MODE_STATUS=ap "$TMP/usr/sbin/rd15-mode-apply" status | grep -qx ap
[ -n "$(find "$TMP/backup" -mindepth 1 -maxdepth 1 -type d -print -quit)" ]
printf 'PASS: Router/AP mode helper simulation, backup, and invalid/duplicate MAC handling\n'

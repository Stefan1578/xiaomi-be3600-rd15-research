# RD15 dual-mode source overlay

Source-only OpenWrt overlay for the Xiaomi BE3600 RD15 Router/AP configuration.

Contents:
- `lib/functions/rd15-mac.sh`: shared ART-derived MAC validator.
- `etc/board.d/02_network`: DSA port mapping and safe LAN MAC selection.
- `etc/uci-defaults/04-network-defaults`: Router-mode first-boot defaults.
- `usr/sbin/rd15-mode-apply`: Router/AP transition helper with backups.
- `www/luci-static/resources/view/rd15-mode/mode.js`: Italian LuCI page.
- Existing menu and rpcd ACL JSON files in the adjacent directories.
- `tests/test-rd15-mac.sh`: host-side MAC validation regression checks.
- `tests/test-rd15-mode-apply.sh`: simulated Router/AP transition tests using stubbed UCI and system commands.
- `tests/test-wireless-country.sh`: verifies the first-boot country override and preservation of existing wireless settings.

This overlay is not a complete firmware build system and is not flashable. It contains no kernel, Xiaomi/QSDK root filesystem, Qualcomm driver binaries, Wi-Fi firmware, board data, ART/calibration, unit identifiers, keys or stock SSH helper. The generalized binary remains unpublished because vendor-component provenance and redistribution rights are not yet established.

See the repository's disclaimer, binary redistribution audit, Ethernet static audit, [device-tree Ethernet topology audit](../docs/RD15-DTB-ETHERNET-TOPOLOGY-2026-12-10.md) and MAC validation rebuild addendum. Hardware 2.5 GbE negotiation is not yet validated. Users outside Italy must change both radio country settings to their local regulatory domain.

# Xiaomi BE3600 RD15 — dual-mode candidate

Build completed: 2026-12-10. Target source revision: r1-4336bc732, OpenWrt 25.12-SNAPSHOT, ARM32 ipq53xx/ipq53xx_32, stock-derived kernel 5.4.213.

Status: **candidate firmware images generated and structurally verified; not hardware validated and not approved for public release.** No router was flashed.

## Selected behavior

First boot is Router mode:
- WAN: DHCP client on port4.
- LAN: 192.168.50.1/24, bridge on ports1–3.
- DHCP pool: 192.168.50.100–192.168.50.249.
- Firewall zones LAN/WAN, LAN-to-WAN forwarding, WAN masquerading and MTU fix.
- IPv6 remains disabled pending device-specific validation.

LuCI menu: Rete → Modalità operativa RD15. The page is in Italian and offers only Router and Punto di accesso. It confirms the network transition before applying it.

Access Point mode:
- Ports1–4 bridged.
- LAN management interface obtains its address from upstream DHCP.
- Both local DHCP scopes (`lan` and isolated `miot`) are disabled.
- The isolated IoT SSIDs are disabled because they depend on the router's local routed subnet; their configuration is retained for Router mode.
- WAN interface removed.

Every transition backs up network, DHCP, firewall, wireless and rd15mode UCI files under /root/rd15-mode-backup/.

MAC handling:
- LAN and WAN are read separately using getmac lan and getmac wan.
- A shared validator at `lib/functions/rd15-mac.sh` rejects malformed, zero, broadcast, multicast, known hardcoded fallback values and duplicate LAN/WAN values.
- Board setup, first-boot defaults and Router-mode transitions all use the same validator.
- When no valid ART address is available, static overrides are removed so the device/driver can supply its normal address.
- No per-unit MAC is embedded in the UCI defaults. The stored DTB does contain two fixed `local-mac-address` values; whether the bootloader patches them per unit is not yet known (see the DTB topology audit).

## Files changed in the rootfs

- lib/functions/rd15-mac.sh
- etc/uci-defaults/04-network-defaults
- etc/uci-defaults/06-wireless-defaults
- etc/board.d/02_network
- usr/sbin/rd15-mode-apply
- www/luci-static/resources/view/rd15-mode/mode.js
- usr/share/luci/menu.d/luci-app-rd15-mode.json

The rpcd ACL and menu/view files are present in the image. Pre-change source copies are in docs/pre-both-mode-20261209/.

## Firmware artifacts

- output/rd15-dual-mode-factory.ubi — 21,364,736 bytes.
- output/rd15-dual-mode-sysupgrade.bin — 21,365,029 bytes.
- output/SHA256SUMS.dual-mode.local — hashes for both images and intermediate rootfs.
- output/metadata-dual-mode.json — sysupgrade metadata.

Current SHA-256 (v4):
- Factory UBI: `4581af3a7de3f231dc5d2db30cb6875140fd04c298458000e0bb9317a58b0db8`
- Sysupgrade: `d30cad368e37e1b7639f5fd73983d425a653825ffc11d5cbaad6aac807f529a4`
- SquashFS: `baf659d7f996527f20436e76dfd44a38cc33e4442600f4f0c5751617a688aec5`
- Padded rootfs: `9372cdd91d0ccd83a32b6207a52f82cffa01809676ef66bfbb7ce130ee50c65a`

The rootfs uses SquashFS 4.0, XZ compression, ARM BCJ, 1 MiB blocks, 256 KiB dictionary, no xattrs, and a /dev/console character device (5:1). It fits the fixed 17,141,760-byte rootfs UBI volume. The 1 MiB block size is within the SquashFS format maximum but remains untested with the device's actual kernel.

UBI was generated with PEB 128 KiB, min I/O 2048, subpage 2048 and VID offset 2048. Inspection reports 163 PEBs, LEB 126,976, kernel 26 blocks, ubi_rootfs 135 blocks and rootfs_data autoresize. Extracted kernel volume is byte-identical to source.

The sysupgrade metadata was appended with the firmware's own ARM fwtool under QEMU user emulation. Metadata extraction matched the JSON, and the fwtool-stripped UBI payload compared byte-for-byte with factory UBI.

## Verification performed

- `sh -n` passed for shared MAC helper, first-boot defaults, mode helper and board.d script.
- 11 host-side MAC validation regression cases passed (valid unicast accepted; malformed, zero, broadcast, multicast and known fallback values rejected).
- Simulated Router/AP mode transition tests passed, including disabling both local DHCP scopes and the isolated IoT SSIDs in AP mode, restoring their Router-mode defaults, and checking timestamped backups and UCI changes.
- Wireless-country first-boot test passed: both radios are set to IT only when the wireless config is first generated.
- node --check passed for LuCI JavaScript.
- JSON parsing passed for rpcd ACL, LuCI menu and sysupgrade metadata.
- All four SHA-256 entries pass sha256sum -c.
- UBI re-extracted successfully; kernel volume matches the source byte-for-byte.
- Re-extracted SquashFS contains the mode scripts, Italian LuCI page, ACL/menu and /dev/console.
- fwtool metadata extraction and raw UBI payload comparison passed.

## Deployment note

The first-boot wireless defaults set the regulatory country to `IT` for this Italian-targeted build. Operators outside Italy must change both radio country settings to their own jurisdiction before enabling Wi-Fi.

## Not verified — release blockers

- Physical WAN/LAN mapping and actual 2.5 GbE negotiation on port4 remain unverified. The stored DTB describes the YT9215 DSA switch, three internal LAN ports, a 2500base-x CPU link and a separate MDIO-attached DP2 path. The candidate contains the YT8821 PHY and YT9215 DSA modules. See `docs/RD15-DTB-ETHERNET-TOPOLOGY-2026-12-10.md`; this is static evidence, not proof of hardware link operation.
- The DTB contains fixed `local-mac-address` values for dp1/dp2. It is not yet known whether the bootloader patches them per unit. Runtime MAC behavior when ART is invalid remains unverified.
- Actual boot with 1 MiB SquashFS blocks on the stock-derived kernel.
- DHCP WAN/LAN, NAT, firewall, Wi-Fi, AP bridge and LuCI mode transitions on hardware.
- MAC behavior on more than one physical unit.
- Recovery/rollback after a failed boot or loss of management access.
- Third-party independent hardware test.
- Qualcomm/vendor binary redistribution rights and complete source/license compliance.

The images are retained as a local candidate package for controlled testing. They are not a validated public release. Do not flash production routers based solely on these static/structural checks.

## Output locations

Firmware: output/
Candidate package: dist/rd15-dual-mode-candidate-v4-2026-12-10.tar.gz


## 10 December 2026 — post-build MAC validation rebuild

The rootfs was updated after the initial candidate build to use one shared MAC validator from board setup, first-boot defaults and Router-mode transitions. The validator rejects malformed, all-zero, all-FF, multicast/group and known fallback MAC values; it also rejects identical LAN/WAN values and removes invalid static UCI overrides. Eleven host-side regression cases passed.

The Factory UBI and Sysupgrade images were rebuilt from this updated rootfs. Structural checks passed again: SquashFS fits the fixed UBI volume, the original stock-derived kernel volume remains byte-identical, the new helper and both Motorcomm Ethernet drivers are present, fwtool metadata extraction matches the JSON, and stripping the sysupgrade trailer reproduces the Factory UBI payload byte-for-byte.

The rebuilt images remain private engineering candidates. Hardware boot, physical 2.5 GbE link negotiation, throughput, Router/AP transitions and recovery are still not verified. Redistribution restrictions are unchanged.


## 10 December 2026 — AP-mode guest DHCP correction and v3 rebuild

A review of `09-guest-network` found that AP mode previously disabled only the main LAN DHCP scope while leaving the isolated IoT (`miot`) DHCP server active. The mode helper now disables both `dhcp.lan` and `dhcp.miot` and disables both isolated IoT SSIDs in AP mode. Their UCI configuration is retained; Router mode restores `dhcp.miot` and the generated guest-radio defaults. The Italian LuCI page documents this behavior.

The simulated mode-transition test now checks these transitions as well as port membership, DHCP, firewall assignments, timestamped backups, duplicate-MAC rejection and invalid-MAC override deletion. Both host-side tests pass.

The Factory UBI and Sysupgrade images were rebuilt again. Factory SHA-256: `992d1b4af662eead194a94444fd3065730b75a3db907f679af2b1de42645816a`; Sysupgrade SHA-256: `8d106926c9b230227d26851b240cbb29ec0ca1e80e0c9fb72d0815e4a74ee7f9`. UBI extraction, kernel volume identity, rootfs contents, fwtool metadata, Factory/Sysupgrade payload identity and all checksums pass.

The images remain private engineering candidates. No router was accessed, flashed or rebooted. Actual 2.5 GbE negotiation, boot, network operation, Wi-Fi and recovery remain unverified. Vendor binary redistribution rights remain unresolved.


## 10 December 2026 — Italian regulatory-domain default

The first-boot wireless defaults now override the inherited `CH` country code with `IT` for both radios. This matches the Italian-targeted distribution. A host-side test verifies that the country code is applied only when the wireless configuration is generated for the first time; existing user wireless configuration is not overwritten. Operators in other jurisdictions must change both radio country settings to the locally permitted code before enabling Wi-Fi.


## 10 December 2026 — v4 image rebuild

The first-boot Wi-Fi generator now overrides the inherited `CH` regulatory code with `IT` for both radios in the Italian-targeted build. The override runs only when `/etc/config/wireless` is generated; existing user settings are not overwritten. Users outside Italy must change both radio country codes to their jurisdiction. A dedicated host-side test passed.

The v4 Factory UBI SHA-256 is `4581af3a7de3f231dc5d2db30cb6875140fd04c298458000e0bb9317a58b0db8`; the v4 Sysupgrade SHA-256 is `d30cad368e37e1b7639f5fd73983d425a653825ffc11d5cbaad6aac807f529a4`. The kernel volume remains byte-identical to the source; rootfs extraction, AP IoT DHCP behavior, country defaults, metadata and payload identity all pass.

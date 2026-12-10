# RD15 dual-mode candidate — MAC validation rebuild addendum

Date: 2026-12-10

## Change

A single shell helper, `root/lib/functions/rd15-mac.sh`, now validates ART-derived MAC addresses consistently in board setup, first-boot defaults and Router-mode transitions. It rejects malformed values, all-zero, all-FF, multicast/group addresses and the three known vendor fallback addresses. It also rejects duplicate LAN/WAN addresses. If an address is invalid or duplicated, the corresponding static UCI MAC override is deleted instead of retaining a stale or fabricated value.

The first-boot script continues to obtain LAN and WAN separately with `/sbin/getmac lan` and `/sbin/getmac wan`. No per-unit MAC is embedded in the UCI defaults. The stored DTB contains fixed `local-mac-address` values for dp1/dp2; whether the bootloader patches them per unit is not yet known and remains a hardware check.

## Regression checks

`dist/source-only/tests/test-rd15-mac.sh` runs 11 host-side cases. Result: **11 passed**. `dist/source-only/tests/test-rd15-mode-apply.sh` runs the Router/AP helper against stubbed UCI, getmac, reload and Wi-Fi commands; it checks port membership, DHCP behavior, firewall assignments, timestamped backups, duplicate-MAC rejection and invalid-MAC override deletion. Result: **passed**. `sh -n` passed for the shared helper, board script, first-boot defaults and mode-switch helper. `node --check` passed for the LuCI view; both JSON files parse successfully.

## Rebuilt image artifacts

- Factory UBI: 21,364,736 bytes; SHA-256 `4581af3a7de3f231dc5d2db30cb6875140fd04c298458000e0bb9317a58b0db8`.
- Sysupgrade: 21,365,029 bytes; SHA-256 `d30cad368e37e1b7639f5fd73983d425a653825ffc11d5cbaad6aac807f529a4`.
- SquashFS payload: 16,908,288 bytes; SHA-256 `baf659d7f996527f20436e76dfd44a38cc33e4442600f4f0c5751617a688aec5`.
- Padded rootfs volume: 17,141,760 bytes; SHA-256 `9372cdd91d0ccd83a32b6207a52f82cffa01809676ef66bfbb7ce130ee50c65a`.

The rebuilt UBI was extracted. Its kernel volume compares byte-for-byte with the stock-derived source kernel. The rootfs contains the new helper, updated network scripts and the YT8821 PHY / YT9215 DSA modules. The Sysupgrade metadata was extracted and compared with the source JSON; removing the fwtool trailer produced a payload byte-identical to the Factory UBI. All four SHA-256 entries pass `sha256sum -c`.

## Remaining limitations

No router was accessed, flashed or rebooted. This is still not a hardware-validated release. In particular, actual 2.5 GbE negotiation and throughput on the physical port4 connector have not been tested. Boot, DHCP, NAT/firewall, Wi-Fi, Router/AP transitions and recovery also remain unverified. Vendor binary redistribution rights remain unresolved, so the firmware images are not published.


## AP-mode guest DHCP correction

A review of `09-guest-network` found a second local DHCP scope on the isolated `miot` subnet. The earlier AP transition disabled only `dhcp.lan`, leaving the IoT DHCP service active. The mode helper now also disables `dhcp.miot` and both isolated IoT SSIDs in AP mode. Their configuration is retained; Router mode re-enables `dhcp.miot` and restores the generated guest-radio defaults. The Italian LuCI page now explains this behavior. The simulated mode-transition regression test covers these cases. The candidate images were rebuilt with this correction in v3. The later v4 rebuild adds the Italian regulatory-domain default and supersedes the v3 image hashes.


The AP-mode v3 rebuild also includes the static DTB topology audit. The DTB describes the YT9215 switch's three user ports, a 2500base-x CPU link to DP1, and a separate MDIO-attached DP2 path. The candidate renames `eth1` to `port4`; exact runtime mapping and the DTB's fixed local MAC values still require hardware verification. See `RD15-DTB-ETHERNET-TOPOLOGY-2026-12-10.md`.


## Italian regulatory domain

The first-boot wireless defaults now set `wireless.radio0.country=IT` and `wireless.radio1.country=IT` after generating the default configuration. This replaces the inherited `CH` default for the Italian-targeted build. The change runs only when `/etc/config/wireless` does not yet exist. Users operating the device outside Italy must set both radios to their own regulatory jurisdiction before enabling Wi-Fi. The host-side country regression test passes.


## v4 Italian Wi-Fi regulatory default

The first-boot wireless defaults set both radio country codes to `IT` for this Italian-targeted build, overriding the inherited `CH` default. This happens only when `/etc/config/wireless` is generated; existing user settings are preserved. Users outside Italy must change both radio country codes to their own jurisdiction. The dedicated country regression test passed. The v4 images were rebuilt and structurally verified; their current hashes are listed above.

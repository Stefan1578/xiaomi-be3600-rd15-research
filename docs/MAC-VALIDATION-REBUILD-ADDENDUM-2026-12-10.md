# RD15 dual-mode candidate — MAC validation rebuild addendum

Date: 2026-12-10

## Change

A single shell helper, `root/lib/functions/rd15-mac.sh`, now validates ART-derived MAC addresses consistently in board setup, first-boot defaults and Router-mode transitions. It rejects malformed values, all-zero, all-FF, multicast/group addresses and the three known vendor fallback addresses. It also rejects duplicate LAN/WAN addresses. If an address is invalid or duplicated, the corresponding static UCI MAC override is deleted instead of retaining a stale or fabricated value.

The first-boot script continues to obtain LAN and WAN separately with `/sbin/getmac lan` and `/sbin/getmac wan`. No per-device MAC is embedded in the image.

## Regression checks

`dist/source-only/tests/test-rd15-mac.sh` runs 11 host-side cases. Result: **11 passed**. `dist/source-only/tests/test-rd15-mode-apply.sh` runs the Router/AP helper against stubbed UCI, getmac, reload and Wi-Fi commands; it checks port membership, DHCP behavior, firewall assignments, timestamped backups, duplicate-MAC rejection and invalid-MAC override deletion. Result: **passed**. `sh -n` passed for the shared helper, board script, first-boot defaults and mode-switch helper. `node --check` passed for the LuCI view; both JSON files parse successfully.

## Rebuilt image artifacts

- Factory UBI: 21,364,736 bytes; SHA-256 `fd157e0840d2865733336fd517dea5822644247c9864824d1e6bcdbcf9ebdd52`.
- Sysupgrade: 21,365,029 bytes; SHA-256 `404c8141e1b19b263947a5c3fb6ba1924746975792bb42b49fd10ed43f52f74e`.
- SquashFS payload: 16,908,288 bytes; SHA-256 `0437eb71efff201a096134ab03ec09607a38c54f1d8bbdf76d9790727dfcb58a`.
- Padded rootfs volume: 17,141,760 bytes; SHA-256 `f4fed2a062bd712a4d823c3c6add483db50b075f2343045a3eaaad632b534b97`.

The rebuilt UBI was extracted. Its kernel volume compares byte-for-byte with the stock-derived source kernel. The rootfs contains the new helper, updated network scripts and the YT8821 PHY / YT9215 DSA modules. The Sysupgrade metadata was extracted and compared with the source JSON; removing the fwtool trailer produced a payload byte-identical to the Factory UBI. All four SHA-256 entries pass `sha256sum -c`.

## Remaining limitations

No router was accessed, flashed or rebooted. This is still not a hardware-validated release. In particular, actual 2.5 GbE negotiation and throughput on the physical port4 connector have not been tested. Boot, DHCP, NAT/firewall, Wi-Fi, Router/AP transitions and recovery also remain unverified. Vendor binary redistribution rights remain unresolved, so the firmware images are not published.

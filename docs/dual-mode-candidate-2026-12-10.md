# Dual-mode candidate — Xiaomi BE3600 RD15 (10 December 2026)

**Status: locally built candidate; not hardware validated; not a public release. No binary assets are published.**

This candidate supersedes the DHCP-only staging variant as the current development output. It preserves the ARM32 RD15 target and stock-derived kernel 5.4.213.

## Configured behavior

First boot is **Router mode**:

- WAN: DHCP client on port4.
- LAN: 192.168.50.1/24 on ports1–3.
- DHCP pool: 192.168.50.100–192.168.50.249.
- LAN/WAN firewall zones, LAN-to-WAN forwarding, WAN masquerading and MTU fix.
- IPv6 remains disabled pending device-specific validation.

LuCI includes an Italian page at **Rete → Modalità operativa RD15**, with two choices:

- **Router:** port4 is WAN; ports1–3 are LAN.
- **Punto di accesso:** all four Ethernet ports are bridged; management address is acquired from upstream DHCP; local DHCP server is disabled.

The mode helper saves timestamped copies of network, DHCP, firewall, wireless and mode UCI configuration before transitions.

LAN and WAN MAC overrides are read separately using the device-local ART helper (getmac lan and getmac wan). Invalid, all-FF, known hardcoded fallback and duplicate LAN/WAN values are rejected. No fixed per-unit MAC is embedded.

## Locally generated images

| Artifact | Size | SHA-256 |
|---|---:|---|
| Factory UBI | 21,364,736 bytes | 98f10106aca01f8646df9b9c4883b429621547b82978823a647e3c54dc454f6a |
| Sysupgrade (UBI + fwtool metadata) | 21,365,039 bytes | 5532dbe5dc7ecbadca97f13948b500919c5bdefafe646d04e480aab5574d726f |

The images are retained locally on the build workstation. They are **not attached to GitHub Releases and are not offered as downloads**.

The root filesystem was rebuilt as SquashFS 4.0 using XZ, ARM BCJ, 1 MiB blocks and a 256 KiB dictionary to fit the fixed UBI rootfs volume. UBI geometry: 163 PEBs, 128 KiB PEB, 126,976-byte LEB; kernel volume 26 blocks, rootfs volume 135 blocks, rootfs_data autoresize.

## Structural checks completed

- Shell syntax checks passed for first-boot defaults, board network script and mode helper.
- JavaScript syntax check passed for the Italian LuCI page.
- JSON parsing passed for rpcd ACL, LuCI menu and sysupgrade metadata.
- All image checksums passed.
- Factory UBI was extracted; the kernel volume matches the source byte-for-byte.
- Extracted SquashFS contains the mode scripts, Italian LuCI page, menu/ACL and /dev/console character device.
- Sysupgrade metadata was extracted and matched; removing the fwtool trailer produced a UBI payload byte-identical to factory UBI.

## Limitations and release blockers

No router was flashed or boot-tested. In particular, the following remain unverified:

1. Whether physical port4 is the intended 2.5 GbE WAN on every supported board revision.
2. Whether the stock-derived kernel boots the 1 MiB SquashFS block layout.
3. DHCP WAN/LAN, NAT, firewall, Wi-Fi, AP bridging and LuCI mode transitions on hardware.
4. MAC behavior on multiple physical units.
5. Recovery/rollback after failed boot or loss of management access.
6. Independent validation on a separate RD15.
7. Redistribution rights for Qualcomm/vendor/QSDK binaries and complete source/license compliance.

**Do not treat these images as a validated release or flash production routers.** The candidate must pass hardware and recovery tests, and vendor redistribution rights must be resolved, before a public binary release is considered.

The exact local build path, source files, checksums and test record are retained in the workstation's r1-universal-dhcp-staging tree.

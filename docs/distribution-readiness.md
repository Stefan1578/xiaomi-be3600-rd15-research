# Distribution readiness — Xiaomi BE3600 RD15

**Status: pre-release. No public flashable release is published yet.**

This document records the current packaging state and the requirements for a safe, generally distributable build. It deliberately separates locally generated candidates from a release suitable for unrelated devices.

## Current dual-mode candidate (10 December 2026)

The current local development output is the Router/Access Point candidate documented in [dual-mode candidate build report](dual-mode-candidate-2026-12-10.md). It supersedes the DHCP-only staging variant as the active candidate.

- First boot: Router mode.
- WAN: DHCP client on port4.
- LAN: 192.168.50.1/24 on ports1–3; DHCP pool 192.168.50.100–249.
- LuCI offers Router and Punto di accesso in Italian.
- AP mode bridges all four Ethernet ports and obtains its management address from upstream DHCP.
- LAN and WAN MAC overrides are read separately from device-local ART; invalid, fallback and duplicate values are rejected.

| Variant | Size | SHA-256 |
|---|---:|---|
| Factory UBI | 21,364,736 bytes | 98f10106aca01f8646df9b9c4883b429621547b82978823a647e3c54dc454f6a |
| Sysupgrade UBI + fwtool metadata | 21,365,039 bytes | 5532dbe5dc7ecbadca97f13948b500919c5bdefafe646d04e480aab5574d726f |

These images are retained locally only. They are not attached to a GitHub Release and are not offered for download. UBI extraction, kernel-volume identity, SquashFS contents, metadata and checksums were verified structurally. No router was flashed or boot-tested.

Important limitations: physical port4 mapping, 1 MiB SquashFS block boot compatibility, DHCP/NAT/firewall/Wi-Fi behavior, AP bridge, LuCI mode transitions, MAC behavior on multiple units, recovery and vendor/QSDK redistribution rights remain unverified. These are not validated release images.

## Earlier DHCP-only staging candidate (9 December 2026)

A DHCP-first candidate was generated locally before the Router/AP mode was selected. It used the same ARM32/QSDK-derived root filesystem and Xiaomi-compatible ARM 5.4.213 kernel.

This DHCP-only image set is **superseded** by the dual-mode candidate above. Do not distribute or flash it as the current build.

## Earlier owner-specific build (5 December 2026)

One owner-specific image set was generated from build revision r1-4336bc732, using the Xiaomi-compatible ARM 5.4.213 kernel and the xiaomi-rd15-qsdk FIT format.

| Variant | Factory UBI | SHA-256 | Sysupgrade | SHA-256 |
|---|---:|---|---:|---|
| Owner's reference unit (.251) | 21,364,736 bytes | 6f2b46fa13ee7957b279e2a111047f277c567bb37cefb5c7767e40a5207bd88a | 21,365,039 bytes | 5ddf5527c6c32aeebda98ffb605ecf23ff4dcc1823b8c6c013f209a098d2e83f |

These earlier images use the owner's static LAN configuration and must not be published as generic downloads.

## Installation evidence and limits

A factory-image installation has been recorded using SSH/SCP, ubiformat on the live-identified inactive UBI/MTD slot, NVRAM boot flags, and reboot. The recorded procedure is [procedura-flash-verificata-2026-12-04.md](procedura-flash-verificata-2026-12-04.md).

That procedure is not a generic copy-and-paste recipe:
- MTD numbering, active/inactive slot and boot flags must be read from each target before writing.
- The documented path is SSH-based and writes the inactive UBI slot. It is not a verified installation through Xiaomi's stock web updater.
- No safe recovery path has been demonstrated for a failed boot or loss of network; physical recovery may be necessary.
- An installation on an owner device does not qualify an unrelated unit.

## Release blockers

A public release must not be tagged or advertised as safe to install until all of these are closed:

1. Universal image validation on a separate test unit, including DHCP discovery, no address collision, hardware-derived MAC assignment and correct bridge/uplink behavior.
2. Exact supported model/board/revision identified; unsupported variants rejected.
3. Independent validation of boot selection, Ethernet, Wi-Fi, LuCI, SSH, reset/reboot and persistent configuration.
4. Recovery path documented and tested, including loss of network access.
5. Installer path verified. Do not label the image stock-GUI-installable without a successful test.
6. Every package, driver and firmware blob inventoried; Qualcomm/vendor/QSDK redistribution rights and corresponding source/notices verified.
7. Exact source revisions, config/feeds manifests, build logs, image sizes and checksums archived; release assets verified against build outputs.
8. User documentation for prerequisites, installation, first-boot discovery, network-conflict handling, rollback/recovery and limitations.

## Publication policy

- Keep owner-specific images, device snapshots, MAC addresses, serial numbers, ART/calibration data, private keys and unredacted backups out of public releases.
- Do not upload the current dual-mode candidate until vendor/QSDK binary redistribution review and hardware/recovery validation are complete.
- Publish only a generic image after the release blockers are closed.
- Use GitHub Releases for binary assets; keep source, build metadata, checksums, notices and installation/recovery instructions in the repository.
- Until a release passes the checks above, describe the project as experimental/pre-release and do not instruct users to flash it.

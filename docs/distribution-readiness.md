# Distribution readiness — Xiaomi BE3600 RD15

**Status: experimental source/research release. The current flashable binaries are not cleared for redistribution and will not be published.**

This document distinguishes the owner-specific firmware configurations from the generalized image built from them.

## Evidence distinction

- The owner-specific source configurations have been operating on two owner-held Xiaomi BE3600 RD15 units.
- The current dual-mode image is a new generalized artifact intended for compatible Chinese-market RD15 units.
- The generalized artifact has passed static/structural image checks, but that exact image has not been installed or boot-tested on hardware. Successful operation of the source configurations does not validate all generalization changes.

No further test on the owner's two devices is assumed or required for this project. Any future hardware validation of the generalized image would need a separate, expendable test unit and an independently established recovery method.

## Current dual-mode candidate (10 December 2026)

The current local development output is the Router/Access Point candidate documented in [dual-mode candidate build report](dual-mode-candidate-2026-12-10.md).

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

These images are retained locally only. UBI extraction, kernel-volume identity, SquashFS contents, metadata and checksums were verified structurally. No router was flashed with this exact generalized candidate.

Important limitations: physical port4 mapping, 1 MiB SquashFS block boot compatibility, DHCP/NAT/firewall/Wi-Fi behavior, AP bridge, LuCI mode transitions, MAC behavior across unrelated units, and recovery remain unverified.

## Earlier DHCP-only staging candidate (9 December 2026)

A DHCP-first candidate was generated locally before the Router/AP mode was selected. It used the same ARM32/QSDK-derived root filesystem and Xiaomi-compatible ARM 5.4.213 kernel.

This DHCP-only image set is **superseded** by the dual-mode candidate above. Do not distribute or flash it as the current build.

## Earlier owner-specific build (5 December 2026)

One owner-specific image set was generated from build revision r1-4336bc732, using the Xiaomi-compatible ARM 5.4.213 kernel and the xiaomi-rd15-qsdk FIT format.

These earlier images use the owner's static LAN configuration and must not be published as generic downloads.

## Installation evidence and limits

A factory-image installation has been recorded using SSH/SCP, ubiformat on the live-identified inactive UBI/MTD slot, NVRAM boot flags, and reboot. The recorded procedure is [procedura-flash-verificata-2026-12-04.md](procedura-flash-verificata-2026-12-04.md).

That procedure is not a generic copy-and-paste recipe:
- MTD numbering, active/inactive slot and boot flags must be read from each target before writing.
- The documented path is SSH-based and writes the inactive UBI slot. It is not a verified installation through Xiaomi's stock web updater.
- No safe recovery path has been demonstrated for a failed boot or loss of network; physical recovery may be necessary.
- An installation on an owner device using an earlier owner-specific image does not qualify the generalized candidate or an unrelated unit.

## Release blockers

1. Exact supported model/board/revision identified; unsupported variants rejected.
2. Independent hardware validation of the generalized image on a separate test unit, including DHCP discovery, no address collision, hardware-derived MAC assignment and correct bridge/uplink behavior.
3. Independent validation of boot selection, Ethernet, Wi-Fi, LuCI, SSH, reset/reboot and persistent configuration.
4. Recovery path documented and tested, including loss of network access.
5. Installer path verified. Do not label the image stock-GUI-installable without a successful test.
6. Every package, driver and firmware blob inventoried; Qualcomm/vendor/QSDK redistribution rights and corresponding source/notices verified.
7. Exact source revisions, config/feeds manifests, build logs, image sizes and checksums archived; release assets verified against build outputs.
8. User documentation for prerequisites, installation, first-boot discovery, network-conflict handling, rollback/recovery and limitations.

## Publication policy

- Keep owner-specific images, device snapshots, MAC addresses, serial numbers, ART/calibration data, private keys and unredacted backups out of public releases.
- Do not upload the current generalized candidate until vendor/QSDK binary redistribution review is complete. A disclaimer does not grant redistribution rights.
- Publish only a generic image after the release blockers are closed or explicitly reclassified with a documented, defensible experimental-release decision.
- Use GitHub Releases for binary assets; keep source, build metadata, checksums, notices and installation/recovery instructions in the repository.
- Until a release passes the required checks, describe the project as experimental/pre-release and do not imply universal RD15 compatibility.

See [the experimental firmware disclaimer](DISCLAIMER.md), [binary redistribution review](BINARY-REDISTRIBUTION-REVIEW.md) and [redistribution decision](REDISTRIBUTION-DECISION.md).

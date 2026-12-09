# Distribution readiness — Xiaomi BE3600 RD15

**Status: pre-release. No public flashable release is published yet.**

This document records the current packaging state and the requirements for a safe, generally distributable build. It deliberately separates the owner's device-specific build from a release suitable for unrelated devices.

## Current build artifact (5 December 2026)

One owner-specific image set was generated from build revision `r1-4336bc732`, using the Xiaomi-compatible ARM 5.4.213 kernel and the `xiaomi-rd15-qsdk` FIT format.

| Variant | Factory UBI | SHA-256 | Sysupgrade | SHA-256 |
|---|---:|---|---:|---|
| Owner's reference unit (.251) | 21,364,736 bytes | `6f2b46fa13ee7957b279e2a111047f277c567bb37cefb5c7767e40a5207bd88a` | 21,365,039 bytes | `5ddf5527c6c32aeebda98ffb605ecf23ff4dcc1823b8c6c013f209a098d2e83f` |

The image reads LAN/WAN MAC addresses from the device's local ART data at first boot; device MAC addresses are not embedded as fixed values. It is **not yet a universal public release image**: its first-boot network script uses the owner's static LAN address. Do not publish this owner-specific image as a generic download.

## Installation evidence and limits

A factory-image installation has been recorded using SSH/SCP, `ubiformat` on the live-identified inactive UBI/MTD slot, NVRAM boot flags, and reboot. The recorded procedure is [procedura-flash-verificata-2026-12-04.md](procedura-flash-verificata-2026-12-04.md).

That procedure is **not** a generic copy-and-paste recipe:
- MTD numbering, active/inactive slot and boot flags must be read from each target before writing.
- The documented path is SSH-based and writes the inactive UBI slot. It is not a verified installation through Xiaomi's stock web updater.
- No safe recovery path has been demonstrated for a failed boot or loss of network; physical recovery may be necessary.
- An installation on an owner device does not qualify an unrelated unit.

## Release blockers

A public release must not be tagged or advertised as safe to install until all of these are closed:

1. **Universal image:** build a neutral first-boot network profile that does not assume the owner's static LAN address and does not collide with a user's existing LAN. Preserve hardware-derived MAC addresses from each device's own ART.
2. **Hardware scope:** identify the exact supported model/board/revision and reject unsupported variants.
3. **Independent validation:** install the release candidate on a separate test unit, verify boot selection, Ethernet, Wi-Fi, LuCI, SSH, reset/reboot and persistent configuration.
4. **Recovery:** document and test a realistic recovery route, including the case where the device is no longer reachable over the network. Until then, clearly state that physical recovery may be required.
5. **Installer path:** decide and verify whether installation is via stock GUI, SSH-based factory installation, or another supported method. Never label the image "stock GUI installable" without a successful test.
6. **Licensing and source compliance:** inventory every package, driver and firmware blob in the image; verify redistribution rights for vendor/QSDK components; publish the corresponding source and notices required by each applicable licence.
7. **Reproducibility and integrity:** archive exact source revisions, config/feeds manifests, build logs, image sizes and SHA-256 checksums; verify the downloaded release assets against the build outputs.
8. **User documentation:** provide prerequisites, exact step-by-step installation, first-boot discovery, network-conflict handling, rollback/recovery, known limitations and a prominent risk warning.

## Publication policy

- Keep owner-specific images, device snapshots, MAC addresses, serial numbers, ART/calibration data, private keys and unredacted backups out of public releases.
- Publish only a generic image after the release blockers are closed.
- Use GitHub Releases for binary assets; keep source, build metadata, checksums, notices and installation/recovery instructions in the repository.
- Until a release passes the checks above, describe the project as experimental/pre-release and do not instruct users to flash it.

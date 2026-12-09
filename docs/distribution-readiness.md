# Distribution readiness — Xiaomi BE3600 RD15

**Status: pre-release. No public flashable release is published yet.**

This document records the current packaging state and the requirements for a safe, generally distributable build. It deliberately separates locally generated candidates from a release suitable for unrelated devices.

## Local DHCP-first candidate (9 December 2026)

A DHCP-first candidate image set has now been generated locally from the recovered ARM32/QSDK-derived root filesystem while preserving the existing Xiaomi-compatible ARM 5.4.213 kernel and `xiaomi-rd15-qsdk` FIT volume.

| Variant | Size | SHA-256 |
|---|---:|---|
| Factory UBI | 21,364,736 bytes | `0ea88d72f29ece02980ce0d6cc7ada7072942ea1017d90cc8e664c49bcda50f1` |
| Sysupgrade UBI + fwtool metadata | 21,365,039 bytes | `2b713a0d7dcde812b023e3b9f81368220b69241e33470076b5c21c65405e4b20` |

These are **local validation artifacts only**; they are not attached to a GitHub Release and are not offered for download.

The candidate's first-boot network profile:
- configures `br-lan` as a DHCP client, with no fixed LAN IPv4 address;
- disables the LAN DHCP server, RA and DHCPv6;
- sets hostname `xiaomi-be3600-rd15`;
- writes a LAN MAC override only when `/sbin/getmac lan` returns the device-local ART value; it does not fall back to a potentially randomized current interface MAC or embed a fixed MAC;
- retains the RD15 port4 GRO workaround.

The kernel volume was verified byte-for-byte against the source volume. The generated UBI image was extracted again and its volume geometry, volume names and staged network script were checked. The sysupgrade metadata was re-read after appending it with fwtool.

**These checks are structural, not hardware validation.** The new images have not been booted on a router; DHCP lease discovery, LuCI, SSH, Ethernet, Wi-Fi, reset/reboot and persistent configuration have not been tested with this candidate. The repack used the archived host SquashFS 4.7.4 tool and recovered rootfs; it is not yet a complete clean-room rebuild from all original source.

## Earlier owner-specific build (5 December 2026)

One owner-specific image set was generated from build revision `r1-4336bc732`, using the Xiaomi-compatible ARM 5.4.213 kernel and the `xiaomi-rd15-qsdk` FIT format.

| Variant | Factory UBI | SHA-256 | Sysupgrade | SHA-256 |
|---|---:|---|---:|---|
| Owner's reference unit (.251) | 21,364,736 bytes | `6f2b46fa13ee7957b279e2a111047f277c567bb37cefb5c7767e40a5207bd88a` | 21,365,039 bytes | `5ddf5527c6c32aeebda98ffb605ecf23ff4dcc1823b8c6c013f209a098d2e83f` |

These earlier images use the owner's static LAN configuration and must not be published as generic downloads.

## Installation evidence and limits

A factory-image installation has been recorded using SSH/SCP, `ubiformat` on the live-identified inactive UBI/MTD slot, NVRAM boot flags, and reboot. The recorded procedure is [procedura-flash-verificata-2026-12-04.md](procedura-flash-verificata-2026-12-04.md).

That procedure is **not** a generic copy-and-paste recipe:
- MTD numbering, active/inactive slot and boot flags must be read from each target before writing.
- The documented path is SSH-based and writes the inactive UBI slot. It is not a verified installation through Xiaomi's stock web updater.
- No safe recovery path has been demonstrated for a failed boot or loss of network; physical recovery may be necessary.
- An installation on an owner device does not qualify an unrelated unit.

## Release blockers

A public release must not be tagged or advertised as safe to install until all of these are closed:

1. **Universal image validation:** boot the DHCP-first candidate on a separate test unit; verify DHCP address discovery, no address collision, hardware-derived MAC assignment, and correct bridge/uplink behavior.
2. **Hardware scope:** identify the exact supported model/board/revision and reject unsupported variants.
3. **Independent validation:** verify boot selection, Ethernet, Wi-Fi, LuCI, SSH, reset/reboot and persistent configuration on an independent unit.
4. **Recovery:** document and test a realistic recovery route, including the case where the device is no longer reachable over the network. Until then, clearly state that physical recovery may be required.
5. **Installer path:** decide and verify whether installation is via stock GUI, SSH-based factory installation, or another supported method. Never label the image "stock GUI installable" without a successful test.
6. **Licensing and source compliance:** inventory every package, driver and firmware blob in the image; verify redistribution rights for vendor/QSDK components; publish the corresponding source and notices required by each applicable licence.
7. **Reproducibility and integrity:** archive exact source revisions, config/feeds manifests, build logs, image sizes and SHA-256 checksums; verify the downloaded release assets against the build outputs.
8. **User documentation:** provide prerequisites, exact step-by-step installation, first-boot discovery, network-conflict handling, rollback/recovery, known limitations and a prominent risk warning.

## Publication policy

- Keep owner-specific images, device snapshots, MAC addresses, serial numbers, ART/calibration data, private keys and unredacted backups out of public releases.
- Do not upload the current local DHCP-first candidate until the vendor/QSDK binary redistribution review and hardware/recovery validation are complete.
- Publish only a generic image after the release blockers are closed.
- Use GitHub Releases for binary assets; keep source, build metadata, checksums, notices and installation/recovery instructions in the repository.
- Until a release passes the checks above, describe the project as experimental/pre-release and do not instruct users to flash it.

# Target-unit live inventory — acquisition report

**Date:** 2026-12-03  
**Result:** authenticated access and live inventory completed  
**Repository scope:** one target unit only

## Access verification

The existing SSH host alias authenticated successfully using the already-authorized ED25519 identity configured for that alias. The SSH server accepted the key and opened a session. No key material or fingerprint is reproduced here.

## Live identity

- OpenWrt 25.12-SNAPSHOT, revision r1-4336bc732
- Target: ipq53xx/ipq53xx_32
- Board: Qualcomm IPQ5332 / AP-MI04.1-C2
- Linux 5.4.213, ARMv7, four logical processors
- Kernel-visible memory: 180,700 KiB
- LuCI and Argon theme installed; Italian translation packages present

## Inventory performed

Read-only inspection covered system board metadata, release, kernel and CPU, memory, MTD map, UBI volumes, mounts and filesystem usage, network devices, UCI network and radio configuration, live wireless status, loaded modules, installed packages, service scripts, device-tree model/compatibility, and boot command line.

No configuration, firmware, boot variables, partition contents, or packages were changed. No reboot was performed.

## Notable configuration/runtime difference

UCI specifies MTU 9000 for both `br-lan` and `port4`; the live kernel reported MTU 1500 on `br-lan` and 9000 on `port4`. This is documented as a discrepancy, not silently normalized.

## Publication hygiene

The published inventory excludes private IP addresses, MAC addresses, SSIDs, BSSIDs, personal hostnames, credentials, SSH keys, serial numbers, and raw dumps. It includes no firmware binary or flash image.

See [the live target-unit inventory](../docs/target-unit-live-inventory.md) for the detailed observations.

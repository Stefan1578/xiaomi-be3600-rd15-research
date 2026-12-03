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

UCI and `ubus` report MTU 9000 for `br-lan`, but the live kernel/sysfs report 1500. `port4` is 9000; wireless bridge members `ath0` and `ath1` and other LAN-facing ports are 1500. The bridge therefore does not currently expose effective MTU 9000. No changes were made and jumbo-frame forwarding across the bridge has not been demonstrated.

## LuCI runtime check

`uhttpd` and `rpcd` were running. The LuCI root page and Argon CSS/JavaScript assets returned HTTP 200; unauthenticated admin routes returned HTTP 403 as expected for protected routes. The ubus LuCI objects were registered, and the system log contained a successful root-login event. This verifies frontend/backend availability and a successful login event, but not every individual page or action.

## Publication hygiene

The published inventory excludes private IP addresses, MAC addresses, SSIDs, BSSIDs, personal hostnames, credentials, SSH keys, serial numbers, and raw dumps. It includes no firmware binary or flash image.

See [the live target-unit inventory](../docs/target-unit-live-inventory.md) for the detailed observations.

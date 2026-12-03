# Live target-unit inventory

**Acquisition date:** 2026-12-03  
**Method:** authenticated SSH session; read-only commands on the running target  
**Scope:** the single Xiaomi BE3600 RD15 research target represented by this repository  
**Safety:** no configuration writes, package operations, reboot, flash, raw firmware export, or partition dump were performed.

## Identity and platform

| Property | Live observation |
|---|---|
| Device-tree model | Qualcomm Technologies, Inc. IPQ5332/AP-MI04.1-C2 |
| Device-tree compatible | `qcom,ipq5332-ap-mi04.1-c2`, `qcom,ipq5332` |
| OpenWrt board name | `qcom,ipq5332-ap-mi04.1-c2` |
| OpenWrt release | `25.12-SNAPSHOT` |
| OpenWrt revision | `r1-4336bc732` |
| OpenWrt target | `ipq53xx/ipq53xx_32` |
| Package architecture | `arm_cortex-a7_neon-vfpv4` |
| Kernel | Linux `5.4.213`, ARMv7, SMP, PREEMPT |
| Kernel build timestamp | 2026-10-26 18:26:37 (from kernel version string) |
| CPU | 4 logical ARMv7 processors; implementer `0x51`, part `0x801`, revision 4 |
| Linux-visible memory | 180,700 KiB MemTotal (approximately 176.5 MiB) |
| Root filesystem type | SquashFS |

The board identifier is a direct live observation. The retail product name is the project identification; it is not inferred from the Device Tree model string.

## Boot and flash layout

Kernel command line:

```
ubi.mtd=rootfs_1 root=mtd:ubi_rootfs rootfstype=squashfs rootwait clk_ignore_unused vmalloc=1G
```

Live MTD partition table (sizes shown in hexadecimal bytes):

| MTD | Name | Size |
|---:|---|---:|
| 0 | 0:SBL1 | 0x00100000 |
| 1 | 0:SBL1_1 | 0x00100000 |
| 2 | 0:MIBIB | 0x00100000 |
| 3 | 0:BOOTCONFIG | 0x00080000 |
| 4 | 0:BOOTCONFIG1 | 0x00080000 |
| 5 | 0:QSEE | 0x00200000 |
| 6 | 0:QSEE_1 | 0x00200000 |
| 7 | 0:DEVCFG | 0x00080000 |
| 8 | 0:DEVCFG_1 | 0x00080000 |
| 9 | 0:TME | 0x00080000 |
| 10 | 0:TME_1 | 0x00080000 |
| 11 | 0:CDT | 0x00080000 |
| 12 | 0:CDT_1 | 0x00080000 |
| 13 | 0:APPSBLENV | 0x00080000 |
| 14 | 0:APPSBL | 0x00100000 |
| 15 | 0:APPSBL_1 | 0x00100000 |
| 16 | 0:TRAINING | 0x00080000 |
| 17 | 0:ART | 0x00200000 |
| 18 | 0:LICENSE | 0x00040000 |
| 19 | rootfs | 0x02a00000 |
| 20 | rootfs_1 | 0x02a00000 |
| 21 | bdata | 0x00080000 |
| 22 | crash | 0x00080000 |
| 23 | overlay | 0x01ac0000 |
| 24 | kernel | 0x0030b532 |
| 25 | ubi_rootfs | 0x01059000 |
| 26 | rootfs_data | 0x01249000 |
| 27 | cfg | 0x01702000 |

UBI state observed at acquisition:

- `ubi0`: 336 logical eraseblocks, 126,976-byte LEB; 3 volumes:
  - `kernel`: 26 LEB, static, state OK
  - `ubi_rootfs`: 135 LEB, dynamic, state OK
  - `rootfs_data`: 151 LEB, dynamic, state OK
- `ubi1`: 214 logical eraseblocks; volume `cfg`: 190 LEB, dynamic, state OK
- Both UBI devices reported zero bad physical eraseblocks.
- `/rom`: 16.3 MiB SquashFS, read-only
- `/overlay`: 15.1 MiB UBIFS; approximately 340 KiB used at acquisition
- `/data` and `/userdisk`: same 19.5 MiB UBIFS volume; approximately 5.6 MiB used

These are observations of the live partition map and mounted filesystems, not a backup or integrity verification of their contents.

## Ethernet and network configuration

Observed logical devices and interfaces:

- LAN bridge: `br-lan`; configured bridge ports are `port1` through `port4`.
- Physical DSA-related interfaces include `lan1`–`lan3` and `port4`.
- `port4` was UP with runtime MTU 9000 and attached to `br-lan`.
- `br-lan` was UP with runtime MTU 1500 at acquisition.
- UCI contains MTU 9000 for both the bridge device and `port4`.

**Runtime clarification (rechecked 2026-12-03):** the persistent UCI value and `ubus` device status report 9000 for `br-lan`, but the kernel interface and sysfs report 1500. `port4` is 9000, while the bridge's wireless member interfaces `ath0` and `ath1` are 1500; the other LAN-facing DSA interfaces observed are also 1500. The bridge therefore does not currently expose an effective 9000-byte MTU. This is a configuration/runtime discrepancy; no changes were made. Jumbo-frame forwarding across the whole bridge has not been demonstrated.

The YT921x switch and PHY drivers were loaded: `yt921x`, `yt_phy_module`, and `tag_yt921x`. The Qualcomm NSS/PPE stack was also present, including `qca_nss_dp`, `qca_nss_ppe`, `qca_nss_sfe`, and `qca_ssdk`.

No private addresses, MAC addresses, hostnames, SSIDs, or network credentials are included.

## Wireless

Two active AP radio interfaces were observed:

| Interface | Band / channel | Mode | Reported transmit power | Reported link rate |
|---|---|---|---:|---:|
| `ath0` | 2.4 GHz / channel 1 | EHT20 | 29 dBm | 6.0 Mbit/s |
| `ath1` | 5 GHz / channel 36 | EHT160 | 23 dBm | 2402.0 Mbit/s |

Both reported WPA2-PSK with CCMP. Network names and BSSIDs are intentionally omitted. UCI reports both radios enabled and country code `IT`; the 2.4 GHz channel is configured as automatic while the live interface was on channel 1. The live 5 GHz interface was on channel 36.

These are instantaneous status readings, not maximum PHY capability or a throughput benchmark.

## Software, drivers and LuCI

- Package manager: `apk`
- Installed package count: 204
- LuCI collection: `luci` version `26.331.75246~a3a5e96`
- LuCI theme: `luci-theme-argon` version `3.2.0-r20261124`
- Argon configuration app: `luci-app-argon-config` version `3.0.0-r20261016`
- Italian language packages observed: base, Argon configuration, firewall, and package manager
- Additional LuCI applications observed: firewall, package manager, and RD15 mode
- Web server: `uhttpd` version `2026.08.24~373145f7-r1`
- RPC daemon: `rpcd` version `2026.10.04~d99f703e-r1`
- Firewall: `firewall4`
- Diagnostics: `iperf3` installed
- Network services include `dnsmasq`, `netifd`, `dropbear`, `odhcpd`
- Vendor wireless stack includes QCA cfg80211, hostap, firmware and supplicant packages.
- Kernel modules include Qualcomm NSS/PPE, YT921x DSA and YT PHY drivers.

The LuCI frontend was rechecked from the management host: the root page returned HTTP 200 and the Argon CSS and LuCI JavaScript assets returned HTTP 200. Unauthenticated requests to the protected LuCI admin routes returned HTTP 403, consistent with access control. `uhttpd` and `rpcd` were both reported running by procd; the `luci`, `luci-rpc`, and related ubus objects were registered. The system log also contained a successful root-login event. This establishes that the frontend, backend services, and login path have been active, but does not constitute a click-through test of every LuCI page or action.

## Resource state at acquisition

- `MemTotal`: 180,700 KiB
- `MemFree`: 35,712 KiB in the initial inventory sample
- `MemAvailable`: 50,968 KiB in the initial inventory sample
- Swap: 0 KiB
- `/overlay`: approximately 340 KiB used of 15.1 MiB
- `/data`: approximately 5.6 MiB used of 19.5 MiB

Memory values are snapshots and naturally vary with system activity.

## Verification limits

This inventory is a point-in-time snapshot. It does not establish:
- exact retail SKU or full physical component bill of materials;
- RAM chip part number or installed physical capacity beyond kernel-visible memory;
- maximum Wi-Fi throughput or real-world RF performance;
- authenticated functional testing of every LuCI page or action;
- integrity of every flash partition or recovery behavior under failure.

No private network identifiers, credentials, SSH material, serial numbers, raw logs, firmware binaries, or partition dumps are published.

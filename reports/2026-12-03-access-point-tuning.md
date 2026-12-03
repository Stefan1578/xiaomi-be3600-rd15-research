# Xiaomi BE3600 RD15 — access-point tuning and LAN benchmark

**Date:** 2026-12-03  
**Management host:** Beelink  
**Targets:** 192.168.0.251 and 192.168.0.252  
**Method:** authenticated SSH using the Beelink alias configured with `~/.ssh/id_ed25519_shared`. Configuration backups were saved locally before changes.

## Common access-point settings applied and verified

- Both radios operate in AP mode and are bridged to `lan`.
- Both units advertise the same SSID, `Wi-Fi` (credentials intentionally omitted).
- 2.4 GHz fixed to channel 1, EHT20.
- 5 GHz fixed to channel 36, EHT160.
- DHCPv4 server remains disabled on LAN (`ignore=1`).
- DHCPv6, router advertisements and NDP are disabled on LAN.
- Bridge `br-lan` and physical port 4 report MTU 9000.
- Port 4 GRO is enabled.
- Both devices report a 2.5-Gbit/s, full-duplex link on port 4.
- Both have iperf3 installed; no package installation was needed.

## Per-device changes and final verification

### 192.168.0.251

The SSID had an unintended trailing space; it was removed. A named `network.br_lan` device section was added, with bridge ports 1–4 and MTU 9000, matching the intended bridge configuration.

The network reload temporarily interrupted SSH. The user subsequently restored/power-cycled the unit. On 2026-12-03, SSH access was re-established and verified using the configured unique key `id_ed25519_shared`. Final live checks confirmed:
- `br-lan` MTU 9000 and UP
- `port4` MTU 9000, UP and attached to `br-lan`
- GRO enabled on port 4
- DHCPv4, DHCPv6, RA and NDP disabled on LAN
- 2.4 GHz AP on channel 1 and 5 GHz AP on channel 36
- both SSIDs exactly `Wi-Fi`

### 192.168.0.252

Automatic channel selection was replaced with fixed 2.4 GHz channel 1 and 5 GHz channel 36. SSID normalized to `Wi-Fi`; GRO enabled on port 4; MTU 9000 explicitly set on the bridge device and port 4; LAN DHCPv6, RA and NDP disabled.

Final SSH checks confirmed bridge MTU 9000, port 4 MTU 9000, GRO enabled, both radios active on the selected channels, and both SSIDs matching.

## Short TCP benchmark

iperf3 tests were run from Beelink to each router, 5 seconds per test, using 1, 4 and 8 parallel TCP streams. Reverse tests used iperf3 `-R`. These are short link-capacity checks, not long-duration stability tests.

| Target | Direction | 1 stream | 4 streams | 8 streams |
|---|---|---:|---:|---:|
| .251 | Beelink → Xiaomi | 2.30 Gbit/s | 2.35 Gbit/s | 2.35 Gbit/s |
| .251 | Xiaomi → Beelink | 1.96 Gbit/s | 2.35 Gbit/s | 2.35 Gbit/s |
| .252 | Beelink → Xiaomi | 2.15 Gbit/s | 2.35 Gbit/s | 2.35 Gbit/s |
| .252 | Xiaomi → Beelink | 0.942 Gbit/s | 0.943 Gbit/s | 0.943 Gbit/s |

The reverse-direction tests recorded TCP retransmissions, particularly with multiple streams. The marked asymmetry on .252 requires a separate controlled retest before attributing it to hardware, CPU, or driver behavior. Temporary iperf3 server processes were stopped after testing.

## MTU interpretation and limits

The physical port 4 and bridge report MTU 9000 on both units. The Beelink test NIC was still configured at MTU 1500 during these iperf3 runs, so jumbo-frame end-to-end forwarding was **not** tested. The 2.5-Gbit/s port link and iperf3 TCP throughput do not establish jumbo-frame path support.

## Local configuration backups

Before editing, configuration archives and UCI snapshots were saved on the Beelink:

`/media/stefan1578/Archivio/Progetti/xiaomi-be3600-rd15-research/backups/2026-12-03-ap-before/`

The archives contain network, wireless, DHCP and firewall configuration. They are local backups and are not published in this repository.

## Security and scope

No Wi-Fi passphrases, SSH private keys, MAC addresses, serial numbers or other device-unique secrets are included. No firmware flash, partition write or bootloader change was performed.

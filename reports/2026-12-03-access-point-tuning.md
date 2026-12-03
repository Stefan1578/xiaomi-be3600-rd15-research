# Xiaomi BE3600 RD15 — access-point tuning and LAN benchmark

**Date:** 2026-12-03  
**Management host:** Beelink  
**Targets:** 192.168.0.251 and 192.168.0.252  
**Method:** authenticated SSH before the final network reload; configuration backups saved locally before changes.

## Common access-point settings applied

- Both radios operate in AP mode and are bridged to `lan`.
- Both units now advertise the same SSID, `Wi-Fi` (credentials intentionally omitted).
- 2.4 GHz fixed to channel 1, EHT20.
- 5 GHz fixed to channel 36, EHT160.
- Regulatory country: IT.
- DHCPv4 server remains disabled on LAN (`ignore=1`).
- DHCPv6 and router advertisements are disabled on LAN.
- Port 4 is configured for MTU 9000 and GRO enabled.
- Both devices report a 2.5-Gbit/s, full-duplex link on port 4.
- Both have iperf3 already installed; no package installation was needed.

## Per-device changes

### 192.168.0.251

The existing settings already included channel 1 / channel 36, MTU 9000 on the bridge and port 4, GRO on port 4, and disabled LAN DHCP/RA. The SSID had an unintended trailing space; this was removed.

A named `network.br_lan` device section matching the working configuration on .252 was then added to make the bridge MTU explicit. The UCI commit and `/etc/init.d/network reload` were issued. Immediately afterward, the LuCI web server still returned HTTP 200, but TCP port 22 refused connections. The final bridge runtime state and SSH recovery therefore remain unverified. A power-cycle is expected to restart the management service; recheck SSH and bridge MTU before treating .251 as fully verified.

### 192.168.0.252

The following differences from .251 were corrected:

- Automatic radio channel selection replaced with fixed 2.4 GHz channel 1 and 5 GHz channel 36.
- SSID normalized to `Wi-Fi`.
- Port 4 GRO enabled.
- MTU 9000 explicitly set on the bridge device and port 4.
- LAN DHCPv6, RA and NDP disabled.

After applying and reloading, SSH remained available. Runtime checks confirmed bridge MTU 9000, port 4 MTU 9000, GRO enabled, both radios active on the selected channels, and both SSIDs matching.

## Short TCP benchmark

iperf3 tests were run from Beelink to each router, 5 seconds per test, using 1, 4 and 8 parallel TCP streams. Reverse tests used iperf3 `-R`. These are short link-capacity checks, not long-duration stability tests.

| Target | Direction | 1 stream | 4 streams | 8 streams |
|---|---|---:|---:|---:|
| .251 | Beelink → Xiaomi | 2.30 Gbit/s | 2.35 Gbit/s | 2.35 Gbit/s |
| .251 | Xiaomi → Beelink | 1.96 Gbit/s | 2.35 Gbit/s | 2.35 Gbit/s |
| .252 | Beelink → Xiaomi | 2.15 Gbit/s | 2.35 Gbit/s | 2.35 Gbit/s |
| .252 | Xiaomi → Beelink | 0.942 Gbit/s | 0.943 Gbit/s | 0.943 Gbit/s |

The reverse-direction tests recorded TCP retransmissions, particularly with multiple streams. The marked asymmetry on .252 requires a separate controlled retest before attributing it to hardware, CPU, or driver behavior. Both routers were idle after the tests; temporary iperf3 server processes were stopped.

## MTU interpretation and limits

The physical port 4 reports MTU 9000 on both units. The Beelink test NIC was still configured at MTU 1500 during these iperf3 runs, so jumbo-frame end-to-end forwarding was **not** tested. On .251, the bridge runtime MTU was observed at 1500 while its wireless member interfaces were active before the final bridge-section change. On .252, the bridge runtime MTU 9000 was confirmed after the change. Verify the .251 bridge after SSH is restored.

## Local configuration backups

Before editing, the following configuration archives and UCI snapshots were saved on the Beelink:

`/media/stefan1578/Archivio/Progetti/xiaomi-be3600-rd15-research/backups/2026-12-03-ap-before/`

The archives contain network, wireless, DHCP and firewall configuration. They are local backups and are not published in this repository.

## Security and scope

No Wi-Fi passphrases, SSH private keys, MAC addresses, serial numbers or other device-unique secrets are included. No firmware flash, partition write, bootloader change or reboot was performed.

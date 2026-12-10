# RD15 Ethernet 2.5 GbE — static audit

Date: 2026-12-10  
Target artifact: generalized dual-mode candidate staging root  
Kernel ABI: `5.4.213`  
Scope: read-only inspection of the generalized dual-mode candidate. No router was accessed, flashed, rebooted, or modified.

## Findings confirmed in the staged root filesystem

1. The image includes `kmod-yt-phy-driver` version `5.4.213-r1`, package metadata describing the Motorcomm YT8821 2.5Gbps PHY driver. Its module is `lib/modules/5.4.213/yt_phy_module.ko`.
2. The YT8821 module contains strings identifying the PHY, a 2500 Mbps mode (`2500_autoNeg`), probe/link-status messages, and the 2.5Gbps PHY description.
3. The image includes `kmod-yt-921x-dsa` version `5.4.213-r2`, package metadata describing the Motorcomm YT9215/YT921x DSA switch driver. Its modules are `yt921x.ko` and `tag_yt921x.ko`.
4. The package database records GPL-2.0 for the YT921x DSA package and GPL-2.0+ for the YT8821 PHY package. These package metadata fields are not a substitute for checking the complete source and notices for a public binary release.
5. Load declarations exist in `/etc/modules-boot.d/57-yt-phy-driver`, `/etc/modules.d/57-yt-phy-driver`, and `/etc/modules.d/58-yt-921x-dsa`. The intended ordering is PHY driver first, then DSA tagger and switch driver.
6. `/lib/preinit/85_rename_eth1` renames `eth1` to `port4` during preinit. The board network script configures `port1` through `port4`; the first-boot network defaults put `port1`–`port3` in `br-lan` and configure `port4` as WAN with DHCP. AP mode bridges all four ports.
7. The staged LuCI page matches the Router/AP configuration and the `192.168.50.1/24` Router-mode subnet.

## Interpretation

The candidate is not missing the 2.5GbE PHY or the YT9215 switch driver. Its software package set contains both relevant Motorcomm drivers, and its intended interface layout assigns the renamed `eth1` interface to `port4` while the board network configuration exposes `port1`–`port4`.

This is strong static evidence that the candidate was assembled with 2.5GbE support in mind. It is not proof of working 2.5GbE on hardware. The staged workspace does not contain the DTS/source needed to independently verify the complete PHY-to-MAC wiring, MDIO address, interface registration, or negotiated link speed. Static strings in a module do not prove that the module probes successfully on every RD15 revision.

## Remaining verification required

On a test unit, without changing persistent firmware as part of this audit:

- confirm `yt_phy_module`, `tag_yt921x`, and `yt921x` load without errors;
- confirm the PHY reports link up at 2500 Mbps with a known-good 2.5GbE peer and cable;
- confirm `port4` is the physical 2.5GbE connector, while `port1`–`port3` map to the three 1GbE LAN ports;
- run bidirectional throughput tests and check errors, drops, resets, and sustained stability;
- repeat link and traffic tests in Router mode and AP mode.

Until these tests pass, describe 2.5GbE as driver-present / statically configured, not hardware-validated.

## Unrelated legacy reference

`/lib/performance_configs.sh` still contains generic `eth1` references, but no caller of that script was found in the staged root filesystem. Do not change those references without confirming whether an external vendor init path invokes the script; the active RD15 network defaults already apply the GRO workaround to `port4`.
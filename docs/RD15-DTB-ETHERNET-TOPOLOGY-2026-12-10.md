# RD15 device-tree Ethernet topology — static audit

Date: 2026-12-10  
Source: stock-derived kernel volume `build/r1/vol0` retained by the candidate.  
Scope: offline binary/device-tree inspection only. No router was accessed, flashed, rebooted or modified.

## Extraction

The kernel volume is a FIT-like FDT container. Its outer FDT header reports 3,192,114 bytes; a second FDT begins at byte offset 3,134,704 and has a total size of 56,563 bytes. The extracted board DTB SHA-256 is:

`e641f8477bf608f52a51d05bcacbf213058bdadcca04ce71a5af37a87785a0e1`

The board DTB identifies `Qualcomm Technologies, Inc. IPQ5332/AP-MI04.1-C2` and compatible `qcom,ipq5332-ap-mi04.1-c2`.

## Ethernet topology encoded in the DTB

1. MDIO controller: `/soc/mdio@90000`, compatible `qcom,qca-mdio` / `qcom,ipq40xx-mdio`.
2. Motorcomm YT9215 switch: child `switch@1d`, MDIO address `0x1d`, compatible `motorcomm,yt9215`.
3. The switch exposes user ports 1, 2 and 3, labelled `lan1`, `lan2` and `lan3`, each using an internal PHY.
4. Switch port 8 is the CPU/uplink port. It has `phy-mode = "2500base-x"` and a fixed link at 2500 Mbps, full duplex, connected to the `dp1` Ethernet controller.
5. The separate `dp2` controller has `qcom,id = 1`, an MDIO bus reference, primary PHY address `0x0c`, secondary PHY address `0x07`, link polling enabled and `phy-mode = "sgmii"`.
6. DT aliases map `ethernet0` to `/soc/dp1` and `ethernet1` to `/soc/dp2`.
7. The candidate preinit script renames Linux interface `eth1` to `port4`. If the NSS-DP driver honours the DT aliases for interface numbering, this places `port4` on `dp2`; the actual runtime mapping still needs hardware confirmation.

The rootfs contains `yt_phy_module.ko` (Motorcomm YT8821 PHY driver) and `yt921x.ko` / `tag_yt921x.ko` (Motorcomm YT9215 DSA driver and tagger). The YT8821 module strings include 2500 Mbps auto-negotiation support. This aligns with the DTB's 2.5G switch uplink and separate MDIO-attached DP2 path, but does not prove that the module binds successfully to the expected PHY or that the external connector negotiates at 2.5G.

## MAC-address caveat

The stored DTB contains two `local-mac-address` properties:

- `dp1`: `04:67:61:91:01:8c`
- `dp2`: `04:67:61:18:40:63`

These are values embedded in the stored DTB, not observed live interface addresses. It is not yet known whether the bootloader patches them from per-unit ART before Linux starts. The candidate's first-boot logic separately reads `getmac lan` and `getmac wan` from ART and applies UCI overrides only when each address passes validation. If ART values are invalid, the UCI overrides are deleted as designed; the resulting runtime addresses then depend on the bootloader/kernel/driver behavior. This must be checked before claiming safe MAC fallback on every unit.

The vendor `getmac` utility maps `wan` to ART offset 0 (`eth0`) and `lan` to ART offset 6 (`eth1`). The candidate deliberately assigns these logical WAN/LAN ART addresses to the Router-mode WAN and LAN roles. The exact correspondence between those ART labels, the runtime `dp1`/`dp2` names and the physical sockets must be validated on hardware; do not silently swap these values based solely on DTS alias order.

## Conclusions

- The stored board DTB explicitly describes a YT9215 DSA switch with three user ports and a 2.5Gbps CPU link.
- It also describes a separate MDIO-attached DP2 path, while the candidate renames `eth1` to `port4`.
- The image contains the matching Motorcomm YT9215 DSA and YT8821 PHY modules.
- This is stronger evidence of intended 2.5GbE support than merely finding driver binaries. It still is not hardware validation.

## Required runtime checks

On a controlled RD15 test unit:

- record `ip -d link`, `/sys/class/net/*/device/of_node`, `ethtool -i`, `ethtool` and PHY/MDIO probe logs before applying any network mode;
- verify which physical connector maps to `eth1`/`port4` and `dp2`;
- verify the YT8821 driver binds at the expected MDIO address and reports 2500 Mbps with a known-good 2.5GbE peer;
- compare runtime MACs with `getmac lan`, `getmac wan`, and the DTB values to establish whether the bootloader patches the DTB and whether logical MAC roles are correct;
- run bidirectional traffic tests in Router and AP modes, recording negotiated speed, errors, drops, resets and sustained throughput.

Until these checks pass, describe the candidate as **2.5GbE driver-present and DTB-configured; hardware link and MAC behavior not yet validated**.

# Technical findings and evidence

Target under investigation: Xiaomi BE3600 RD15, board AP-MI04.1-C2, Qualcomm IPQ5332. Stock firmware examined: Xiaomi 1.0.87 and 1.0.106.

## 1. YT9215S: vendor CPU port 5 versus DSA port 8

### Direct observations
- Xiaomi stock etc/config/port_map assigns LAN1/LAN2/LAN3 to switch PHY 3/2/1 on eth0.
- The vendor logical switch map calls its CPU port 5.
- Stock yt_switch.ko contains YT9215S, SMI/MDIO, swconfig and CPU-port related strings.
- The YT921x DSA binding models YT9215S internal PHYs at ports 0–4 and external GMACs at ports 8–9.
- The candidate Device Tree maps DSA port 8 to PPE port 2 using a 2500BASE-X fixed link.

### Interpretation
The vendor's 5 and DSA's 8 are not interchangeable hardware port numbers. They belong to different software representations. Evidence from the stock configuration, YT921x port model and RD15 reference topology supports this functional relationship:

~~~
vendor logical CPU port 5
  → YT9215S external GMAC / DSA port 8
  → PPE port 2
~~~

This is a strong reconstruction, not a live register/PHY/link measurement on the target unit. Hardware revision differences remain possible.

## 2. GPIO51 and shared MDIO reset

The candidate kernel tree contains 0387-net-mdio-ipq5332-shared-phy-reset.patch. The compiled mdio-ipq4019.o references GPIO descriptor APIs including devm_gpiod_get_array_optional and gpiod_set_value_cansleep, confirming that the reset consumer is present in the built object.

Candidate sequence:
1. Enable Ethernet LDO and wait 100 ms.
2. Enable MDIO/UNIPHY clocks and wait 10 ms.
3. Assert GPIO reset for 100 ms.
4. Release reset.

The candidate DTS uses phy-reset-gpios on TLMM GPIO51 with active-low polarity.

### Unresolved polarity issue
The inspected Xiaomi stock DTBs use the legacy property phy-reset-gpio with flag value 0. That legacy property does not provide the same standard descriptor polarity semantics as phy-reset-gpios. The Qualcomm reference sequence supports the candidate active-low interpretation, but does not prove that the exact RD15 target board has the same wiring or polarity.

**Required next test:** RAM-only boot with console/log capture and a reversible reset experiment. Do not use NAND writes to discover reset polarity.

The vendor module also contains yt-hw-reset strings, but that separate path must not be conflated with the MDIO GPIO51 reset consumer.

## 3. IPQ5332 PCS and UNIPHY topology

The candidate DTB describes two PCS blocks at:
- 0x07a00000, size 0x10000
- 0x07b00000, size 0x10000

The stock DTB exposes one combined ESS/UNIPHY region at 0x07a00000, size 0x20000. A two-instance split is therefore a candidate interpretation of that region.

Linux 6.12's pcs-qcom-ipq9574.c driver has an OF match for qcom,ipq9574-pcs. It supports 2500BASE-X, but its match table does not establish IPQ5332 support. A Qualcomm PPE architecture reference indicates that IPQ5332 has a related PPE topology with two front-panel MAC/UNIPHY PCS instances. Architectural similarity does not prove that PCS register layouts and reset/clock programming are identical.

A separate RD15 reference test reportedly validated PCS0 at 2.5 Gb/s. That does not validate PCS1, the CPU-switch path or this target device.

**Required next test:** confirm the IPQ5332 PCS register map and compatible through an authoritative driver/binding or a RAM-only live test of both PCS instances.

## 4. PPE and port mapping candidate

The v3 review DTS maps:
- PPE port 1 as eth1, SGMII with in-band status, PHY address 0x0c and fallback PHY 0x07, PCS0.
- PPE port 2 as eth0, 2500BASE-X fixed link, PCS1.
- YT9215S DSA port 8 to PPE port 2 at 2500BASE-X.

This mapping is a working hypothesis assembled from stock port_map data, vendor module behavior and the RD15 reference topology. It is not verified by live carrier, PHY IDs or switch-register reads on the target.

## 5. Potential value to upstream developers

The useful contribution is the evidence trail showing:
- why vendor CPU-port number 5 should not be copied literally into a DSA port declaration;
- where the proposed DSA port 8 to PPE port 2 relationship comes from;
- the exact GPIO51 reset consumer and timing in the candidate kernel patch;
- the legacy-versus-standard GPIO property/polarity ambiguity;
- the distinction between architectural similarity and proven IPQ5332 PCS driver compatibility.

Please correct or extend these findings with source references or reproducible hardware logs.

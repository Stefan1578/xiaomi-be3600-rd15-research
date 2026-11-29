# Source inventory and method

This document records the classes of artifacts used in the 2026-11-29 investigation. It is intended to help another developer reproduce or challenge the analysis.

## Firmware-side evidence

- Xiaomi BE3600 RD15 stock firmware builds 1.0.87 and 1.0.106.
- Decompiled stock Device Tree blobs, including the Ethernet/ESS/UNIPHY and MDIO nodes.
- Stock root filesystem configuration, especially etc/config/port_map.
- Vendor switch module yt_switch.ko, inspected for YT9215S, SMI/MDIO, swconfig and CPU-port strings.
- Stock environment/default values consulted for uart_en and boot_wait.

The repository does not redistribute Xiaomi firmware, proprietary modules or complete stock DTBs.

## OpenWrt and Linux-side evidence

- OpenWrt source tree: 25.12.6.
- Linux kernel build tree: 6.12.112.
- Candidate board DTS: ipq5332-xiaomi-be3600-rd15.dts.
- Candidate reset patch: 0387-net-mdio-ipq5332-shared-phy-reset.patch.
- Candidate binding changes: patches 0388 and 0389.
- Compiled object inspected: mdio-ipq4019.o.
- PCS driver inspected: drivers/net/pcs/pcs-qcom-ipq9574.c.
- Binding schemas checked: qcom,ipq4019-mdio.yaml, qcom,ipq9574-ppe.yaml, qcom,ipq9574-pcs.yaml and motorcomm,yt921x.yaml.

## Checks performed

- Candidate DTS compiled into a DTB using Linux 6.12.112.
- The DTB was decompiled and inspected for reset GPIO, clocks, MDIO switch, DSA CPU port, PPE link and PCS nodes.
- The compiled MDIO object was inspected for GPIO descriptor API references.
- dt-doc-validate completed successfully for the four listed binding schemas.
- Patches 0388 and 0389 were reversed and reapplied to temporary schema copies; the round trip produced no differences.
- A full-tree dt-validate run was not completed because it caused excessive CPU load and was stopped.

## Important evidence gaps

- No live PHY IDs, carrier state, switch registers or PCS register values were captured from the target router.
- No live read of the target's MTD/UBI layout or boot flags was completed during the final audit session.
- The reported PCS0 2.5 Gb/s result comes from a separate RD15 reference unit, not the target router.
- The exact target-unit reset polarity and no-opening recovery path remain unproven.

## Reproducibility and provenance

The audit DTB SHA-256 is recorded in README.md and docs/validation-matrix.md. The original working-tree DTS and build artifacts are not mirrored here yet. A future source snapshot should include the exact OpenWrt base commit, all patch files, compiler/toolchain versions and hashes before any patch is described as reproducible.

No upstream pull request or issue is claimed by this repository. It is a research note intended to make the evidence reviewable and invite corrections.

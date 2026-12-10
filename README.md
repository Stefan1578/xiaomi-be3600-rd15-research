# Xiaomi BE3600 RD15 — OpenWrt research

Reverse-engineering and firmware generalization research for the Xiaomi BE3600 RD15, board AP-MI04.1-C2 / Qualcomm IPQ5332. The goal is to turn owner-specific configurations into a generic build for other compatible Chinese-market RD15 units.

**Status: experimental source/research release; no flashable binary is published.** The source configurations have been operating on two owner-held RD15 units. The current generalized Router/Access Point candidate is a separate artifact: it has passed structural image and packaging checks, but that exact generalized image has not been installed or boot-tested on hardware. Its behavior on other units is therefore not guaranteed.

The candidate uses the Xiaomi-compatible ARM32 5.4.213 kernel. It starts in Router mode (WAN DHCP on port4; LAN 192.168.50.1/24 on ports1–3) and offers an Italian LuCI selector for Router and Access Point modes. The image files remain local and are not currently offered as public downloads. The independently authored configuration and LuCI files are published as a [source-only overlay](overlay/README.md). This overlay is not a complete build system or a flashable image. See the [dual-mode candidate report](docs/dual-mode-candidate-2026-12-10.md), [distribution readiness](docs/distribution-readiness.md), [redistribution decision](docs/REDISTRIBUTION-DECISION.md) and [experimental firmware disclaimer](docs/DISCLAIMER.md).

For the previously used first SSH access to Xiaomi stock firmware, see [RD15 installation and SSH guide](docs/INSTALLAZIONE.md). It documents password retrieval followed by temporary Dropbear activation. The third-party helper's upstream URL and license still need verification.

## Live target status

A read-only inventory was collected over authenticated SSH on 2026-12-03. It records the running OpenWrt revision, board identifier, kernel, CPU, memory, MTD/UBI layout, network and wireless status, loaded drivers, LuCI packages, and current storage usage.

- [Live target-unit inventory](docs/target-unit-live-inventory.md)
- [2026-12-03 acquisition report](reports/2026-12-03-target-unit-live-inventory.md)
- [2026-12-03 access-point tuning and LAN benchmarks](reports/2026-12-03-access-point-tuning.md)
- [Distribution readiness and release blockers](docs/distribution-readiness.md)

The live inventory supersedes earlier statements about the target's software state. Device-specific dumps and identifiers are not release assets.

## Research scope and evidence levels

The repository separates:
- **Observed live on target** — queried directly from a running system.
- **Observed in files/builds** — directly verified in inspected artifacts.
- **Corroborated inference** — supported by multiple sources, but not directly read from the live target.
- **Unverified on target** — requires controlled validation.

## Existing research findings

1. Vendor CPU-port numbering and DSA numbering are different namespaces. Xiaomi's stock port map calls the CPU port 5; the YT921x DSA model describes external GMAC ports 8 and 9. The RD15 candidate maps DSA port 8 to PPE port 2 at 2500BASE-X. Evidence strongly supports this functional mapping, but it is not a live read from the target unit.
2. GPIO51 reset is implemented in the candidate MDIO driver path. Patch 0387 adds a GPIO-descriptor consumer and a reset sequence after Ethernet LDO and MDIO/UNIPHY clock setup. Exact reset polarity/timing still needs controlled validation.
3. IPQ5332 PCS compatibility is not proven by the current Linux match table. Linux 6.12's pcs-qcom-ipq9574 driver matches qcom,ipq9574-pcs; two PCS/UNIPHY instances and 2500BASE-X support do not prove register-layout equivalence for IPQ5332.
4. A safe remote recovery path has not been demonstrated. A failed boot or loss of network may require physical recovery.

See docs/findings.md, docs/validation-matrix.md, docs/recovery-and-safety.md and reports/2026-11-29-audit.md.

## Reproduction identity

The recorded DTS compile used Linux 6.12.112. Generated DTB SHA-256:

~~~
ba7f2b7562fc3a8f41da6857f85838200247c0a9a685d9c4393fbd53d4c3e1ce
~~~

This identifies the audit's compiled DTB, not a firmware image.

## Contributions

Corrections backed by source links, exact firmware versions, reproducible commands or logs are welcome. Do not post serial numbers, MAC addresses, private keys, unlock tokens or unredacted device dumps. See CONTRIBUTING.md.

## Disclaimer

Experimental hardware research. The generalized image is not certified, and its installation risks include loss of network access or device recovery. Read [the full disclaimer](docs/DISCLAIMER.md) and the release-readiness document before considering installation.

## Latest technical audits

- [v4 build status](docs/BUILD-STATUS-2026-12-10.md) — current image hashes, static checks, unresolved hardware and redistribution gates.
- [Ethernet 2.5 GbE static audit](docs/ETHERNET-2P5G-STATIC-AUDIT-2026-12-10.md) — Motorcomm YT8821/YT9215 driver presence and remaining hardware checks.
- [MAC validation rebuild addendum](docs/MAC-VALIDATION-REBUILD-ADDENDUM-2026-12-10.md) — shared ART MAC validation, Router/AP and Wi-Fi country regression tests, and rebuilt private candidate checks.
- [RD15 device-tree Ethernet topology](docs/RD15-DTB-ETHERNET-TOPOLOGY-2026-12-10.md) — extracted DTB mapping for YT9215, DP1/DP2, 2.5G links and unresolved MAC behavior.

The v4 generalized firmware candidate defaults both Wi-Fi radios to country code `IT` on first boot; users elsewhere must change it. The images remain unpublished: vendor binary redistribution rights are unresolved, and physical 2.5 GbE operation has not been validated on hardware.

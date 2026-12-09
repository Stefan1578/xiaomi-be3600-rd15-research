# Xiaomi BE3600 RD15 — OpenWrt research

Reverse-engineering and live-system research for the Xiaomi BE3600 RD15, board AP-MI04.1-C2 / Qualcomm IPQ5332. The work focuses on Ethernet, the YT921x switch, reset sequencing, PCS topology, vendor acceleration, and safe recovery constraints.

**Status: pre-release research — no public flashable firmware release is available yet.** Factory UBI and sysupgrade images were generated for the owner's reference unit on 2026-12-05, but they are not yet suitable as a universal download. The first-boot network configuration is specific to the owner's LAN, the stock Xiaomi web-updater path has not been verified, and a recovery path for failed boots has not been demonstrated. See [distribution readiness](docs/distribution-readiness.md) before attempting any installation.

## Live target status

A read-only inventory was collected over authenticated SSH on 2026-12-03. It records the running OpenWrt revision, board identifier, kernel, CPU, memory, MTD/UBI layout, network and wireless status, loaded drivers, LuCI packages, and current storage usage.

- [Live target-unit inventory](docs/target-unit-live-inventory.md)
- [2026-12-03 acquisition report](reports/2026-12-03-target-unit-live-inventory.md)
- [2026-12-03 access-point tuning and LAN benchmarks](reports/2026-12-03-access-point-tuning.md)
- [Distribution readiness and release blockers](docs/distribution-readiness.md)

The live inventory supersedes the earlier statement that the target had not been flashed or persistently modified. Historical research notes remain useful but must not be mistaken for the current live software state.

## Research scope and evidence levels

The repository separates:
- **Observed live on target** — queried directly from the running system.
- **Observed in files/builds** — directly verified in inspected artifacts.
- **Corroborated inference** — supported by multiple sources, but not directly read from the live target.
- **Unverified on target** — requires further controlled validation.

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

This identifies the audit's compiled DTB, not a firmware image. Firmware artifacts found during the audit were dated 2026-11-28 and predated the 2026-11-29 DTS changes; they must not be used as validation of the later candidate.

## Contributions

Corrections backed by source links, exact firmware versions, reproducible commands or logs are welcome. Do not post serial numbers, MAC addresses, private keys, unlock tokens or unredacted device dumps. See CONTRIBUTING.md.

## Disclaimer

Experimental hardware research. It may contain incomplete or incorrect hypotheses. It is not endorsed by Xiaomi, Qualcomm, Motorcomm or the OpenWrt project. Do not flash candidate files to a device based on this repository alone.

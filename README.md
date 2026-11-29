# Xiaomi BE3600 RD15 — OpenWrt research

Reverse-engineering notes for the Xiaomi BE3600 RD15 (board AP-MI04.1-C2, Qualcomm IPQ5332), focused on Ethernet, the YT9215S switch, reset sequencing, PCS topology and recovery constraints.

**Status: research only — not a flashable firmware release.** No firmware in this repository is approved for installation. The target router used during this investigation was not flashed, rebooted, or modified persistently.

## Why this repository exists

The work collected evidence from Xiaomi stock firmware 1.0.87/1.0.106, Linux 6.12 build artifacts, Device Tree candidates, the YT921x DSA binding, and a separate RD15 reference test. It records cross-layer relationships that can be confusing when moving from the vendor swconfig model to DSA.

This repository separates:
- **Observed in files/builds** — directly verified in inspected artifacts.
- **Corroborated inference** — supported by multiple sources, but not read from the target hardware.
- **Unverified on target** — requires a RAM-boot/live test or hardware-level evidence.

## Main findings

1. Vendor CPU-port numbering and DSA numbering are different namespaces. Xiaomi's stock port map calls the CPU port 5; the YT921x DSA model describes external GMAC ports 8 and 9. The RD15 candidate maps DSA port 8 to PPE port 2 at 2500BASE-X. Evidence strongly supports this functional mapping, but it is not a live read from the target unit.
2. GPIO51 reset is implemented in the candidate MDIO driver path. Patch 0387 adds a GPIO-descriptor consumer and a reset sequence after Ethernet LDO and MDIO/UNIPHY clock setup. Exact reset polarity/timing still needs RAM-only validation on the target.
3. IPQ5332 PCS compatibility is not proven by the current Linux match table. Linux 6.12's pcs-qcom-ipq9574 driver matches qcom,ipq9574-pcs; two PCS/UNIPHY instances and 2500BASE-X support do not prove register-layout equivalence for IPQ5332.
4. A safe remote recovery path has not been demonstrated. Returning to the Xiaomi slot depends on OpenWrt booting with LAN/SSH reachable. A failed boot or lost network may require 1.8 V UART and physical access.

See docs/findings.md, docs/validation-matrix.md, docs/recovery-and-safety.md and reports/2026-11-29-audit.md.

## Reproduction identity

The recorded DTS compile used Linux 6.12.112. Generated DTB SHA-256:

~~~
ba7f2b7562fc3a8f41da6857f85838200247c0a9a685d9c4393fbd53d4c3e1ce
~~~

This identifies the audit's compiled DTB, not a firmware image. Firmware artifacts found during the audit were dated 2026-11-28 and predated the 2026-11-29 DTS changes; they must not be used as validation of the later candidate.

## Contributions

Corrections backed by source links, exact firmware versions, reproducible commands or logs are welcome. Identify the RD15 board revision and stock firmware version. Do not post serial numbers, MAC addresses, private keys, unlock tokens or unredacted device dumps. See CONTRIBUTING.md.

## Disclaimer

Experimental hardware research. It may contain incomplete or incorrect hypotheses. It is not endorsed by Xiaomi, Qualcomm, Motorcomm or the OpenWrt project. Do not flash candidate files to a device based on this repository alone.

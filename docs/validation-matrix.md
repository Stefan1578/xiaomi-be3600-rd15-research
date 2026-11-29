# Validation matrix

Audit date: 2026-11-29.

| Item | Result | Evidence level | Remaining work |
|---|---|---|---|
| Candidate DTS compiles | Pass | Direct build result, Linux 6.12.112 | Rebuild after changes |
| Decompiled DTB contains GPIO51, MDIO/UNIPHY clocks, YT9215 node, DSA port 8 to PPE2 and two PCS nodes | Pass | Direct DTB inspection | Live hardware check |
| MDIO reset consumer is in compiled object | Pass | GPIO descriptor symbols in mdio-ipq4019.o | Verify reset waveform/polarity |
| GPIO51 active-low interpretation | Open | Candidate property and Qualcomm reference; stock uses legacy property | RAM-only test on target |
| Vendor CPU port 5 to DSA port 8 functional mapping | Strongly supported | Stock port map, vendor module strings, YT921x binding and RD15 reference topology | Live PHY/link/register confirmation |
| PCS0 at 2.5 Gb/s | Reported on separate RD15 reference | Not target-unit evidence | Reproduce with exact test log |
| PCS1 / CPU DSA link | Not verified | Candidate DTS only | Live RAM test and driver/register validation |
| IPQ5332 compatibility with IPQ9574 PCS driver | Not established | Driver match table lists qcom,ipq9574-pcs | IPQ5332-specific binding/driver proof |
| Four binding YAML files pass dt-doc-validate | Pass | Exit 0 for MDIO, PPE, PCS and YT921x schemas | Review binding changes upstream |
| Full-tree dt-validate | Incomplete | Run stopped due to excessive CPU load | Rerun with constrained scope/resources |
| Router live PHY IDs/carrier/MTD/UBI/boot flags | Not collected | SSH attempt did not open a shell | Obtain safe read-only access |
| Remote recovery without opening device | Not proven | Recovery depends on network reachability; UART may be needed otherwise | Demonstrate reliable rollback before flash |
| Flash/sysupgrade safety | Blocked | platform guard rejects sysupgrade and NAND writes | Keep blocked until critical gates pass |

## Build artifact identity

- Kernel source/build version: Linux 6.12.112.
- Compiled DTB SHA-256: ba7f2b7562fc3a8f41da6857f85838200247c0a9a685d9c4393fbd53d4c3e1ce.
- The compiled DTB is a build artifact, not a boot-tested firmware image.
- Firmware images found during the audit were timestamped 2026-11-28 and predated the DTS changes made on 2026-11-29. They are stale for the later candidate.

## Validation terminology

- **Pass** means the specific static/build check completed successfully. It does not imply the router boots.
- **Strongly supported** means multiple artifacts support an interpretation, but target hardware confirmation is missing.
- **Open / Not verified** means no positive conclusion should be drawn.
- **Blocked** means installation must not proceed.

# Recovery constraints and flash gate

## Current decision: do not flash

The recovery requirement for this project is strict: a failure must be recoverable without opening the router. That has not been demonstrated.

The documented rd15-slot boot-stock path is useful only when OpenWrt has booted far enough for LAN and SSH access. If the candidate fails before networking is available, this command cannot be relied upon.

The inspected stock environment indicates:
- uart_en=0
- boot_wait=off

Therefore, interrupting serial autoboot is not enabled in the inspected stock profile. The documented fallback for an unbootable or network-inaccessible device requires 1.8 V UART and physical access. The automatic A/B fallback is described in available material, but its trigger threshold and behavior have not been qualified on the target router; it is not a recovery guarantee.

## Additional blockers

1. GPIO51 reset polarity and timing have not been tested on the target board.
2. IPQ5332 PCS register compatibility is not established by the Linux 6.12 IPQ9574 PCS driver's OF match table.
3. The target's live PHY IDs, carrier state, switch registers, MTD/UBI layout and boot flags have not been read.
4. Firmware artifacts present during the audit predate the latest DTS edits.
5. Platform code intentionally retains guards that reject sysupgrade and NAND writes.

## Minimum gates before installation

- Identify exact board revision and stock firmware build.
- Establish a repeatable read-only recovery inventory: partitions, boot environment, A/B slot metadata and recovery triggers.
- Prove a rollback route that does not depend on the candidate OS reaching userspace or networking.
- Validate GPIO51 reset behavior on a RAM-only image with serial/log capture.
- Validate both PCS instances and the switch CPU link on target hardware.
- Build a fresh image from the exact reviewed source and verify its hashes.
- Review the final image and installation method independently.

If any gate depends on opening the enclosure or attaching UART, it does not meet the stated no-opening recovery requirement.

## Safety record

During the 2026-11-29 audit:
- no NAND write was performed;
- no firmware was flashed;
- the target router was not rebooted;
- no persistent SSH or boot-environment changes were made.

Keep these constraints until recovery and hardware-validation gates are satisfied.

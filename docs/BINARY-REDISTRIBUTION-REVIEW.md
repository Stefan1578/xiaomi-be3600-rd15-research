# Binary redistribution review — current status

**Result: not cleared for binary redistribution.**

A preliminary inspection of the locally assembled dual-mode root filesystem and candidate package was performed on 10 December 2026.

## What was inspected

- The assembled candidate root filesystem under `build/r1-universal-dhcp-staging/root`.
- The package contents under `build/r1-universal-dhcp-staging/dist/package`.
- Common license, copyright, notice, SPDX, package-control and opkg metadata locations.

## Findings

- No rootfs package database or `/usr/lib/opkg/info` package metadata was present in the inspected staging tree.
- No per-component license/copyright/notice inventory was found in the inspected rootfs/package paths.
- The build uses a vendor/QSDK-derived root filesystem and includes vendor-specific firmware and drivers. The current evidence does not establish the redistribution terms for those components.
- The upstream URL and license for the third-party `ZeroHzzzz-v0.2.0` SSH helper documented in [INSTALLAZIONE.md](INSTALLAZIONE.md) are also not yet verified.

These findings do **not** prove that the components are unlicensed or non-redistributable. They mean that the required evidence is currently missing.

## Required work before publishing firmware binaries

1. Recover the exact source archive/repository and revision for every vendor/QSDK component.
2. Recover the complete build configuration, package selection, feeds and package manifests from the build environment.
3. Identify each binary blob, driver, package and firmware file, including its copyright holder and license.
4. Check whether redistribution of the binary, modified binary and any required source/notices is permitted.
5. Include required license texts, copyright notices, source offers and attribution in the release.
6. Verify that the third-party SSH helper may be linked or redistributed; do not bundle it unless its license permits this.
7. Record the review evidence and the final decision for each component.

## Publication decision

Do not attach the current Factory UBI or Sysupgrade image to a public release until this review is complete. A disclaimer, non-commercial label or user-acceptance statement does not grant rights to redistribute third-party software.

The source code and independently authored documentation may be published under an explicitly chosen license, but that license must not be presented as covering vendor binaries or other third-party components whose terms are different or unknown.

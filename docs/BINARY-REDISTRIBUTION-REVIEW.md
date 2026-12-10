# Binary redistribution review — current status

**Result: not cleared for binary redistribution. The current firmware binaries will not be published.**

A preliminary inspection of the locally assembled dual-mode root filesystem and candidate package was performed on 10 December 2026.

## What was inspected

- The assembled candidate root filesystem under `build/r1-universal-dhcp-staging/root`.
- The package contents under `build/r1-universal-dhcp-staging/dist/package`.
- The rootfs package selection recorded in `/etc/apk/world`.
- Common license, copyright, notice, SPDX, package-control and opkg metadata locations.
- The separate source-only RD15 research tree's `LICENSE`, `LICENSING.md` and vendor-firmware staging documentation.

## Confirmed candidate contents

The rootfs package selection includes vendor-specific components, including:

- `base-files-vendor`, `libc-vendor`, `libgcc-vendor`, `libopenssl-vendor` and vendor libnl/roxml compatibility libraries;
- Qualcomm `kmod-qca-nss-*`, `kmod-qca-cnss`, `kmod-qca-mcs` and `kmod-qca-ssdk-nohnat` modules;
- `qca-cfg80211-vendor`, `qca-hostap-vendor`, `qca-wpa-supplicant-vendor`, `qca-cnss-daemon-vendor`, `qca-qmi-framework-vendor` and `qca-firmware-vendor-rd15`;
- Xiaomi/Qualcomm Wi-Fi firmware, board data and integration scripts.

The candidate staging tree did not contain a complete package database, component-level license inventory, SPDX manifest or the corresponding vendor redistribution notices. The package list establishes what is included; it does not establish the license terms.

## Source-only tree distinction

The separate RD15 OpenWrt source tree is explicitly licensed GPL-2.0-only by default and explicitly states that Xiaomi/Qualcomm firmware, board files and per-device calibration are not covered by that repository license. Its local staging approach copies required vendor files from a firmware image supplied by the device owner and warns not to publish generated trees or images.

That source-only repository is not the same build as this stock-derived kernel 5.4.213 dual-mode candidate. Its license notice cannot be used to relicense the vendor files embedded in this candidate.

## Licensing evidence and limits

- Xiaomi's published router EULA contains restrictions concerning modification, redistribution and repackaging of the software. Its application to a particular device, firmware, user and jurisdiction requires legal interpretation.
- Qualcomm's public `qca-sdk-nss-fw` license permits certain binary redistribution subject to conditions, but it applies to the material identified by that repository. It does not prove that the separately extracted Xiaomi/QSDK components in this image are covered by the same license.
- Other Qualcomm firmware license texts contain their own conditions and cannot be assigned to unidentified blobs without matching provenance.

References:
- Xiaomi router EULA: https://www.miwifi.com/router/eula/privacy/mirouterEULA_en.html
- Qualcomm NSS firmware license: https://github.com/quic/qca-sdk-nss-fw/blob/main/LICENSE.md
- Qualcomm firmware license example: https://kernel.googlesource.com/pub/scm/linux/kernel/git/firmware/linux-firmware.git/+/refs/tags/20250211/LICENSE.qcom

## Decision

Do not publish the current Factory UBI, Sysupgrade image, or any archive containing the candidate firmware/rootfs. The repository remains a source/research release. The local 5.4.213 candidate remains a private engineering artifact.

## What would clear a future binary release

For every vendor package, kernel module, firmware blob and userspace library:

1. identify exact provenance, version and copyright holder;
2. obtain the exact applicable license and redistribution notice;
3. confirm permission to redistribute the component inside a modified combined firmware image;
4. include every required copyright notice, license text, attribution and source offer;
5. obtain written permission where the published terms do not grant the required rights, or remove/replace the component.

A disclaimer, non-commercial label or user-acceptance statement does not grant redistribution rights. A BYO-stock-firmware local build model avoids the project distributing those vendor files, but does not automatically settle whether a user may extract, modify or install them under the applicable terms.

See [REDISTRIBUTION-DECISION.md](REDISTRIBUTION-DECISION.md) for the project's publication policy.

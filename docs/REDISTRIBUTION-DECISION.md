# Redistribution decision — Xiaomi BE3600 RD15 generalized build

**Decision: do not publish the current Factory UBI or Sysupgrade binary. Publish the research, independently authored changes and build documentation only.**

This is not a conclusion that every vendor component is non-redistributable. It is a conclusion that the current artifact does not carry enough component-level licensing evidence to establish permission to redistribute it.

## What the actual candidate contains

The generalized candidate was assembled from a Xiaomi/QSDK-derived root filesystem and retains the stock-derived 5.4.213 kernel. The local rootfs package selection recorded in `/etc/apk/world` includes, among other vendor components:

- Qualcomm NSS/PPE/ECM and SSDK kernel modules;
- Qualcomm vendor Wi-Fi/cfg80211/hostapd/supplicant components;
- Qualcomm CNSS/QMI userspace components and RD15 Wi-Fi firmware;
- vendor libc, libgcc, OpenSSL, libnl and related compatibility libraries;
- Xiaomi/vendor base-files and integration scripts.

The candidate staging tree did not contain a complete package database, component-level license inventory, SPDX manifest or the corresponding vendor redistribution notices. A filename or package name is not proof of a license.

## Relevant public licensing evidence

1. The Xiaomi router EULA located during this review grants a personal, non-transferable, non-exclusive use license and includes restrictions concerning modification, redistribution and repackaging of the software. Its applicability to a particular owner, region, device and firmware version requires legal interpretation; it is a material risk indicator, not a definitive legal opinion: https://www.miwifi.com/router/eula/privacy/mirouterEULA_en.html
2. Qualcomm's public `qca-sdk-nss-fw` repository has a binary redistribution license with chipset-use, notice and other conditions. That license applies to the material identified by that repository; it does **not** prove that the separately extracted Xiaomi/QSDK files in this candidate are covered by the same license: https://github.com/quic/qca-sdk-nss-fw/blob/main/LICENSE.md
3. Qualcomm firmware licensing examples in the Linux firmware ecosystem also impose conditions such as binary-only distribution, Qualcomm-platform use and inclusion of the license text. They cannot be applied to unidentified blobs without matching their provenance and exact license: https://kernel.googlesource.com/pub/scm/linux/kernel/git/firmware/linux-firmware.git/+/refs/tags/20250211/LICENSE.qcom

The separate source-only RD15 research tree's GPL-2.0-only notice expressly excludes Xiaomi/Qualcomm firmware, board files and per-device calibration. That source license cannot be used to relicense the vendor payload.

## What can be published now

- Research notes, hardware findings and reproducible analysis that do not disclose private device data.
- Independently authored configuration logic, LuCI view, helper scripts and patches, after checking their upstream origins and preserving applicable notices.
- Build documentation and instructions that identify the vendor inputs users must obtain independently.
- Hashes and metadata for private/local artifacts may be documented, but do not publish the binary payload or any device-unique ART, bdata, calibration, MAC, serial, key or backup data.

## What cannot be published from the present evidence

- The current `rd15-dual-mode-factory.ubi` or `rd15-dual-mode-sysupgrade.bin`.
- A tarball containing those images or a copied Xiaomi/QSDK root filesystem.
- Extracted Qualcomm firmware, board files, vendor modules or proprietary userspace libraries.
- The third-party stock SSH helper until its upstream provenance and license are verified.

## Conditions to reopen binary publication

For every vendor package, kernel module, firmware blob and userspace library, identify the exact source/release and copyright holder, obtain the applicable license/redistribution notice, confirm that redistribution in a modified combined firmware image is permitted, and include every required notice/source offer. Where the terms are not public or do not grant the required rights, obtain written permission from the rights holder or omit/replace that component.

A local build process that asks a user to supply their own stock firmware can avoid the project distributing those vendor files, but it does not by itself settle whether extracting, modifying or installing that software is permitted under the applicable terms. Do not describe this route as legally cleared without reviewing the relevant terms and law.

## Final release layout

Until the evidence above exists, the public repository remains a source/research release. The current 5.4.213 generalized image remains a private engineering artifact and is not attached to GitHub Releases. This is the only defensible publication decision on the evidence currently available.

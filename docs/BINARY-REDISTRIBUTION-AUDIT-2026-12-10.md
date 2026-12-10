# RD15 binary redistribution audit — 10 December 2026

## Scope and method

This is a technical inventory of the locally staged dual-mode candidate, not a legal opinion and not a grant of redistribution rights. The inspected tree is the root filesystem of the local candidate. The package inventory was read from `lib/apk/db/installed`; the declared package selection was cross-checked against `etc/apk/world`. The filesystem was searched for license/copyright/notice/SPDX files. Firmware and kernel-module directories were inventoried. No router was accessed or modified during this audit.

## Results

- APK database records: **202 packages**.
- Records with an empty APK `L:` license field: **27 packages**.
- No license/copyright/notice/SPDX files were found inside the staged root filesystem.
- The staging project contains no complete per-component SPDX manifest or corresponding vendor license bundle.
- The rootfs contains 227 files matching broad binary categories (`.ko`, shared libraries and firmware-like binary extensions); this is a count for triage, not a count of proprietary files.

An empty APK license field means the metadata is incomplete; it does **not** prove that the package is unlicensed or non-redistributable.

## Packages with missing license metadata

| Package | Version | Recorded origin |
|---|---|---|
| base-files-vendor | 1.0-r1 | vendor_feed/base-files-vendor |
| kmod-qca-cnss | 5.4.213.2023.11.16~17fe2f63-r1 | feeds/base/kernel/qca-cnss |
| kmod-qca-wifi-lowmem-profile-vendor | 5.4.213_git-r1 | vendor_feed/kmod-qca-wifi-lowmem-profile-vendor |
| libc-vendor | 1.1.24-r1 | vendor_feed/libc-vendor |
| libgcc-vendor | 7.5.0-r1 | vendor_feed/libgcc-vendor |
| libnl-core-vendor | 3.4.0-r2 | vendor_feed/libnl-core-vendor |
| libnl-genl-vendor | 3.4.0-r2 | vendor_feed/libnl-genl-vendor |
| libnl-nf-vendor | 3.4.0-r2 | vendor_feed/libnl-nf-vendor |
| libnl-route-vendor | 3.4.0-r2 | vendor_feed/libnl-route-vendor |
| libnl-vendor | 3.4.0-r2 | vendor_feed/libnl-vendor |
| libopenssl-vendor | 1.1.1l-r1 | vendor_feed/libopenssl-vendor |
| libpthread-vendor | 1.1.24-r1 | vendor_feed/libpthread-vendor |
| libroxml-vendor | 2.3.0-r2 | vendor_feed/libroxml-vendor |
| librt-vendor | 1.1.24-r1 | vendor_feed/librt-vendor |
| nvram-env | 1 | feeds/base/utils/nvram-env |
| qca-cfg80211-vendor | 1.0_git-r1 | vendor_feed/qca-cfg80211-vendor |
| qca-cfg80211tool-vendor | 1.0_git-r1 | vendor_feed/qca-cfg80211tool-vendor |
| qca-cnss-daemon-vendor | 1.0_git-r1 | vendor_feed/qca-cnss-daemon-vendor |
| qca-firmware-vendor-rd15 | 0-r1 | vendor_feed/qca-firmware-vendor |
| qca-hostap-vendor | 1.0_git-r1 | vendor_feed/qca-hostap-vendor |
| qca-hostapd-cli | 2022.09.16~01944c09-r1 | feeds/base/network/utils/qca-hostapd-cli |
| qca-qmi-framework-vendor | 1.0_git-r1 | vendor_feed/qca-qmi-framework-vendor |
| qca-ssdk-shell | 2023.11.23~5a3e1d6d-r1 | feeds/base/network/utils/qca-ssdk-shell |
| qca-wifi-scripts | 1-r1 | feeds/base/network/utils/qca-wifi-scripts |
| qca-wpa-cli | 2022.09.16~01944c09-r1 | feeds/base/network/utils/qca-wpa-cli |
| qca-wpa-supplicant-vendor | 1.0_git-r1 | vendor_feed/qca-wpa-supplicant-vendor |
| wififw_mount_script | 1-r1 | feeds/base/network/utils/wififw_mount_script |

The same APK metadata records ISC and GPL identifiers for several QCA NSS/SSDK modules (for example `kmod-qca-nss-dp`, `kmod-qca-nss-ppe` and `kmod-qca-ssdk-nohnat`). Those identifiers must be checked against the exact source corresponding to each binary, including modifications, build scripts and any separate firmware or userspace dependencies. A package-level license field alone is not sufficient evidence for every file shipped in the image.

## High-priority review groups

1. **Qualcomm wireless stack:** `qca-cfg80211-vendor`, `qca-hostap-vendor`, `qca-wpa-supplicant-vendor`, `qca-cnss-daemon-vendor`, `qca-qmi-framework-vendor`, `qca-firmware-vendor-rd15`, `kmod-qca-cnss`, `kmod-qca-wifi-lowmem-profile-vendor`, and the QCA kernel modules.
2. **Vendor compatibility libraries:** `libc-vendor`, `libgcc-vendor`, `libpthread-vendor`, `librt-vendor`, `libnl-*-vendor`, `libopenssl-vendor`, `libroxml-vendor`.
3. **Xiaomi integration:** `base-files-vendor`, `nvram-env`, board scripts, device-specific integration and firmware packaging.
4. **Firmware and board data:** IPQ5332/QCN6432 firmware files, board data and calibration-like files. Their origin, intended scope (generic model data versus per-unit calibration), licensing and redistribution conditions have not yet been established. Do not publish these files or a complete image containing them until reviewed.
5. **Kernel:** the stock-derived 5.4.213 kernel and its complete corresponding source, patches, configuration and notices must be audited separately. Byte-identical preservation does not itself establish redistribution compliance.

## Additional findings

- The rootfs includes QCA firmware/board-data trees under `lib/firmware/IPQ5332` and `lib/firmware/qcn6432`.
- Files named `bdwlan.b13` and `bdwlan.b0060` are present. Their hashes were recorded locally during triage; they have not been classified as generic or per-device data.
- The network scripts contain comparisons against three known fallback MAC values. In the reviewed locations they are rejection conditions, not assignments; this should remain covered by regression tests.
- No serial number or concrete unit MAC was found in the searched text configuration locations. This limited grep is not a full binary/privacy scan.

## Release decision

**Current Factory UBI, Sysupgrade and archives containing the candidate firmware remain private engineering artifacts. Do not publish them as binaries yet.**

This is a precautionary release gate, not a conclusion that every vendor component is prohibited from redistribution. The current evidence is insufficient to demonstrate permission and satisfy all source/notice obligations.

## Required next work

1. Recover the exact source repositories, commits, package recipes and binary package archives used to build every vendor-origin package.
2. Obtain the actual license texts and notices supplied with those packages, and map each package to its installed files.
3. For GPL/LGPL components, verify the exact corresponding source, patches, build scripts, configuration and written offer/notice obligations as applicable.
4. Obtain written redistribution permission or authoritative license terms for components whose rights remain unclear, especially Xiaomi/QSDK integration and wireless firmware.
5. Classify every firmware/board-data/calibration file as generic or unit-specific; exclude any per-unit identity, calibration, ART, keys or secrets from a universal public image.
6. Generate a complete SBOM/SPDX and a notices bundle from the exact final image, then repeat the audit against the release artifact.
7. Keep the current image unpublished until the above gates are closed.

## Boundaries

This audit did not flash either router, access `.251` or `.252`, alter the candidate image, contact Xiaomi/Qualcomm, or obtain legal advice. It does not certify that the current image is safe to install or lawful to redistribute.


## Source-material availability check

A follow-up read-only search of the Beelink project workspace found no vendor source-feed checkout (no `feeds` or `vendor_feed` source directories), no retained `.apk` or `.ipk` package archives for the installed packages, and no separate source archives for the vendor packages. The available local trees are extracted root filesystems and the generated candidate/overlay artifacts. The APK package cache directory contains installed-file lists and metadata support files, not the original package archives.

This means the present workspace is not sufficient to produce a complete corresponding-source bundle or to reconstruct reliable package-level provenance. In particular, the vendor package names and version strings are not a substitute for source archives, commit IDs, patches, build recipes or the license texts shipped upstream.

**Audit status:** initial inventory complete; source/provenance recovery blocked by missing feed and package-source material. Next useful technical step is to identify the exact upstream firmware/build origin and recover the corresponding source packages and notices from an authorized/public source, then map their contents to the installed files. Do not infer redistribution permission from package names or from a generic Qualcomm license covering a different repository.

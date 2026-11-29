# Review patch series

These are review artifacts, not production patches.

1. v2-review.patch — initial audit-driven DTS revision relative to the pre-audit DTS snapshot. It changes the YT9215 DSA representation, candidate CPU link and PPE mapping, and records PCS/GPIO uncertainties.
2. v3-review.patch — incremental revision from v2 to v3. It restores the GPIO descriptor property with an explicit warning, refines the vendor CPU-port/DSA numbering explanation, and adjusts PPE port 1 back to SGMII with in-band status.

The v3 patch is an incremental diff against the v2 review DTS, not a standalone patch against upstream OpenWrt. The hunk timestamps and paths reflect the original local working tree. Neither patch is flash authorization.

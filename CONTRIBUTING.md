# Contributing

Technical corrections and additional RD15 evidence are welcome.

## Please include

- Exact product and board revision (for example, RD15 / AP-MI04.1-C2).
- Xiaomi stock firmware version and build identifier.
- Kernel version, patch revision and exact DTS commit/hash.
- Reproducible commands and relevant, redacted output.
- Whether evidence comes from static source inspection, a build, RAM-only boot or persistent installation.
- For Ethernet tests: PHY address/ID, MAC/PPE/DSA port, negotiated mode, carrier state and test direction.

## Safety and privacy

- Do not submit private SSH keys, passwords, unlock tokens, serial numbers, MAC addresses, public IPs or unredacted configuration dumps.
- Do not test NAND writes or flash procedures unless the recovery path is already independently proven.
- Prefer RAM-only tests and read-only inspection.
- Mark hypotheses clearly; do not report a DTS compile as a successful boot.

## Patch submissions

Keep patches small and explain the evidence behind each change. A patch depending on an unverified register map or GPIO polarity must remain explicitly experimental.

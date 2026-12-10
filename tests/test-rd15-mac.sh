#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
. "$ROOT/overlay/lib/functions/rd15-mac.sh"
pass=0
fail=0
expect_valid() {
    if rd15_valid_mac "$1"; then pass=$((pass + 1)); else echo "FAIL expected valid: $1"; fail=$((fail + 1)); fi
}
expect_invalid() {
    if rd15_valid_mac "$1"; then echo "FAIL expected invalid: $1"; fail=$((fail + 1)); else pass=$((pass + 1)); fi
}
expect_valid 02:11:22:33:44:55
expect_valid 8c:29:c3:60:34:40
expect_invalid ''
expect_invalid invalid
expect_invalid 00:00:00:00:00:00
expect_invalid ff:ff:ff:ff:ff:ff
expect_invalid 01:11:22:33:44:55
expect_invalid 03:11:22:33:44:55
expect_invalid 8c:29:c3:60:34:41
expect_invalid 8c:29:c3:60:34:42
expect_invalid 8c:29:c3:60:34:43
[ "$fail" -eq 0 ] || exit 1
printf 'PASS: %s MAC validation cases
' "$pass"

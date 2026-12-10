#!/bin/sh
# Validate ART-derived MAC addresses before writing UCI overrides.
# Reject malformed, zero, broadcast, multicast and known vendor fallback values.
# SPDX-License-Identifier: GPL-2.0-only
rd15_valid_mac() {
    rd15_mac=$(printf '%s' "${1:-}" | tr 'A-F' 'a-f')
    printf '%s\n' "$rd15_mac" | grep -Eq '^([0-9a-f]{2}:){5}[0-9a-f]{2}$' || return 1
    case "$rd15_mac" in
        00:00:00:00:00:00|ff:ff:ff:ff:ff:ff|\
        8c:29:c3:60:34:41|8c:29:c3:60:34:42|8c:29:c3:60:34:43)
            return 1
            ;;
    esac
    rd15_first_octet=${rd15_mac%%:*}
    # The low bit of the first octet marks multicast/group addresses.
    [ $((0x$rd15_first_octet & 1)) -eq 0 ] || return 1
    return 0
}

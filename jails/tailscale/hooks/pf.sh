#!/bin/sh
#
# Requires pf to be enabled and the host's /etc/pf.conf to contain:
#
#     anchor "jails/*"
#

set -eu

die()
{
    echo "pf.sh: ${APPJAIL_JAILNAME}: $*" >&2
    exit 1
}

pfctl -s info 2>/dev/null | grep -q '^Status: Enabled' ||
    die "pf is not enabled"
pfctl -s rules 2>/dev/null | grep -Fq 'anchor "jails/*"' ||
    die 'host pf.conf has no anchor "jails/*"'

dns_addr=$(grep -m 1 '^nameserver' "${APPJAIL_JAILDIR}/etc/resolv.conf" | cut -w -f 2)
if [ -z "${dns_addr}" ]; then
    die "no nameserver in the jail's resolv.conf"
fi

pfctl -a "jails/${APPJAIL_JAILNAME}" -D "jail_if=ea_${APPJAIL_JAILNAME}" \
    -D "dns_addr=${dns_addr}" -f "$(dirname -- "$0")/files/pf.conf"

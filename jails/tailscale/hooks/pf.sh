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

pfctl -a "jails/${APPJAIL_JAILNAME}" -D "jail_if=ea_${APPJAIL_JAILNAME}" \
    -f "$(dirname -- "$0")/files/pf.conf"

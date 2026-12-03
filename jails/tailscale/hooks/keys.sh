#!/bin/sh
#
# Collects keys/*.pub from this jail and from the jail being deployed
#

set -eu

die()
{
    echo "keys.sh: ${APPJAIL_JAILNAME}: $*" >&2
    exit 1
}

out="${APPJAIL_JAILDIR}/tmp/authorized_keys"

for key in "$(dirname -- "$0")"/../keys/*.pub "${APPJAIL_PWD}"/keys/*.pub; do
    [ -f "${key}" ] && cat -- "${key}"
done | sort -u > "${out}"

[ -s "${out}" ] || die "no SSH keys found in keys/"

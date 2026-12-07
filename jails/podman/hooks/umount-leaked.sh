#!/bin/sh
#
# Unmounts the mounts Podman leaks inside this jail
#
# FreeBSD records a nullfs file mount made inside a jail under a path relative
# to the jail, so neither the jail nor the host can unmount it by path.
# Only the host can remove them (by fsid)...
#
#   umount-leaked.sh       mounts whose source is gone (cron job)
#   umount-leaked.sh all   every Podman mount (STOP hook)
#
# Remove this hook once the kernel fix (https://reviews.freebsd.org/D59464)
# and ocijail fix (https://github.com/dfr/ocijail/pull/25) are released
#

set -eu

mode="${1:-leaked}"
root="${APPJAIL_JAILDIR}"

mount -v | tail -r |
    sed -nE 's/^(.*) on (.*) \(([a-z0-9]+),.*fsid ([0-9a-f]+).*/\1 \2 \3 \4/p' |
    while read -r src dst type fsid; do
        # Only this jail's Podman vfs driver
        if [ "${dst#*/containers/storage/vfs/}" = "${dst}" ]; then
            continue
        fi

        # While running, only file mounts whose source is already gone
        if [ "${mode}" != all ]; then
            if [ "${type}" != nullfs ] || [ -e "${root}${src}" ]; then
                continue
            fi
        fi

        umount -f "${fsid}"
    done

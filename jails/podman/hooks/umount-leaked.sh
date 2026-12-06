#!/bin/sh
#
# Unmounts the nullfs file mounts Podman leaks inside this jail.
#
# FreeBSD records a nullfs file mount made inside a jail under a path relative
# to the jail, so neither the jail nor the host can unmount it by path.
# Only the host can remove them (by fsid)...
#
# Remove this hook once the kernel fix (https://reviews.freebsd.org/D59464)
# is in a release.
#

set -eu

root="${APPJAIL_JAILDIR}"

mount -t nullfs -v |
    sed -nE 's/^(.*) on (.*) \(nullfs.*fsid ([0-9a-f]+).*/\1 \2 \3/p' |
    while read -r src dst fsid; do
        case "${src}" in
            /var/tmp/buildah*/* | */containers/storage/*) ;;
            *) continue ;;
        esac

        case "${dst}" in
            */containers/storage/*) ;;
            *) continue ;;
        esac

        if [ ! -e "${root}${src}" ] && [ ! -e "${dst}" ]; then
            umount -f "${fsid}"
        fi
    done

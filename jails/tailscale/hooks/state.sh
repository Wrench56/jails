#!/bin/sh
#
# Keeps the jail's Tailscale state on the host
# This way a rebuild of a Tailscale jail or an
# inheritor never needs a new Tailscale hostname/login.
#

set -eu

state="/usr/local/appjail/state/${APPJAIL_JAILNAME}/tailscale"
mountpoint="/var/db/tailscale"

install -d -m 0700 "${state}"

if ! appjail fstab jail "${APPJAIL_JAILNAME}" list | grep -q -- "${mountpoint}"; then
    appjail fstab jail "${APPJAIL_JAILNAME}" set \
        -d "${state}" -m "${mountpoint}" -N tailscale-state
fi

appjail fstab jail "${APPJAIL_JAILNAME}" compile
appjail fstab jail "${APPJAIL_JAILNAME}" mount -a

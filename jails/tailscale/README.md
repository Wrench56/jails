# tailscale

Hardened Tailscale jail with SSH. The jail can reach the internet, but not
the host, the LAN or other private ranges.

## Requirements

pf must be enabled and the host's `/etc/pf.conf` must contain:

```
nat-anchor "appjail-nat/jail/*"
anchor "jails/*"
```

## Deploy

Put your SSH public keys in `keys/` as `*.pub` files (Git does not track them), then:

```sh
make deploy JAIL=tailscale [NAME=<name>] [ARGS="-- --username <user>"]
```

The jail name must be 12 characters or less. The default user is `remote`.

Then log in to Tailscale:

```sh
make shell JAIL=tailscale
tailscale up
```

## Firewall

Rules live in `hooks/files/pf.conf`.

```sh
appjail run -s pf-reload tailscale   # apply changes
pfctl -a jails/tailscale -sr         # show loaded rules
```

## Reuse

If you are reusing the hardened tailscale jail, make sure you `INCLUDE firewall.makejail` last so that previous network-reliant operations can finish.

```text
INCLUDE ../common/base.makejail
INCLUDE ../tailscale/base.makejail

# your stuff

INCLUDE ../tailscale/firewall.makejail
```

The jail options and network come from `../common/base.makejail`, see the
[layout rules](../../README.md#layout).

The jail gets the keys from `tailscale/keys/` plus its own `keys/`.

To leave out Tailscale, pass `ARGS="-- --tailscale no"`.

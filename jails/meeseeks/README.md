# Meeseeks

A host jail for [Meeseeks](https://github.com/Wrench56/meeseeks) with Tailscale integration.

The jail runs `sshd`, Podman and `meeseeksd`. Podman's containers are jails nested in this one, sharing its network, so they stay behind the tailscale jail's firewall.

## Requirements

On the host:

- pf with the anchors from the [tailscale jail](../tailscale/README.md).

## Deploy

Put your SSH public keys in `keys/` as `*.pub` files, then:

```sh
make deploy JAIL=meeseeks
```

Pass `ARGS="-- --meeseeks_ref <branch or commit>"` to build something other than `main`.

> [!NOTE]
> The first start of `meeseeksd` builds every template, which takes a while.

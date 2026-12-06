# Meeseeks

A host jail for [Meeseeks](https://github.com/Wrench56/meeseeks) with Tailscale integration.

The jail runs `sshd`, Podman and `meeseeksd`. Podman comes from the [podman jail](../podman/README.md).

## Requirements

On the host:

- Everything the [podman jail](../podman/README.md#requirements) needs, with `meeseeks` as the jail in its cron job.

## Deploy

Put your SSH public keys in `keys/` as `*.pub` files, then:

```sh
make deploy JAIL=meeseeks
```

Pass `ARGS="-- --meeseeks_ref <branch or commit>"` to build something other than `main`.

> [!NOTE]
> The first start of `meeseeksd` builds every template, which takes a while.

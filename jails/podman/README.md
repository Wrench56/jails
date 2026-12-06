# Podman

Podman inside a thin jail behind a virtual network with NAT. Its containers are jails nested in this one. `AppJail.setup`'s pf rules keep it away from the host and private ranges.

Running Podman nested in a jail hits several FreeBSD and Podman bugs, worked around in `base.makejail`.

## Requirements

On the host:

- Unfortunately, Podman unpacks image layers with `chroot()` while holding directories open, which FreeBSD refuses for jailed processes by default. To enable this behaviour, run:
  ```sh
  sysctl kern.chroot_allow_open_directories=2
  echo kern.chroot_allow_open_directories=2 >> /etc/sysctl.conf
  ```
- A cron job that removes the mounts FreeBSD leaks for Podman inside jails ([D59464](https://reviews.freebsd.org/D59464)). In `/etc/crontab`:
  ```text
  */15  *  *  *  *  root  appjail run -s umount-leaked <jail>
  ```

## Deploy

```sh
make deploy JAIL=podman [NAME=<name>]
```

## Reuse

```text
INCLUDE ../common/base.makejail

# additional boot requirements

INCLUDE ../podman/base.makejail

# your stuff
```

`base.makejail` restarts the jail to apply its jail parameters, which might cause issues unless the layout rules are followed!

## Workarounds and their upstream fixes

| Workaround | Remove when |
|---|---|
| Podman binary patched to mount `/dev` with `ruleset=0` | Podman's devfs ruleset becomes configurable ([podman#30031](https://github.com/podman-container-tools/podman/issues/30031)) |
| Host networking only | Podman's network jails inherit the parent's ruleset and `enforce_statfs` |
| `vfs` storage driver | ZFS-backed storage works in jails (unfortunately, not planned) |
| `kern.chroot_allow_open_directories=2` | Podman unpacks image layers without `chroot()` |
| `umount-leaked` cron job | [D59464](https://reviews.freebsd.org/D59464) and [ocijail#25](https://github.com/dfr/ocijail/pull/25) |

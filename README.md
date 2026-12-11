# ssh-remote

Sets up a reverse SSH tunnel (`ssh -R`) at system startup. Useful when a
machine without a public IP needs to be reached through another server that
has one.

Supports **systemd** (template unit) and **OpenRC** (multi-instance symlinks).

## Install

Build packages (requires `rpmbuild` and/or `dpkg-deb`):

```sh
make rpm    # → build/ssh-remote-*-1*.noarch.rpm
make deb    # → build/ssh-remote_*-1_all.deb
```

Install the package for your distro, then configure an instance as below.

## Configuration

Shared settings live under `/etc/ssh-remote/`.

1. Copy the example and edit values:

   ```sh
   cp /etc/ssh-remote/ssh-remote.example /etc/ssh-remote/ssh-remote.home
   ```

   Variables: `remote_port`, `destination_port` (default `22` in OpenRC;
   set explicitly for systemd), `identityfile`, `remote_user`, `remote_host`.

2. Place a passwordless private key at the path in `identityfile` (mode `0600`).

3. Pin the bounce host key (required; host-key checking is enabled):

   ```sh
   mkdir -p /etc/ssh-remote
   ssh-keyscan -H example.com >> /etc/ssh-remote/known_hosts
   ```

### systemd

```sh
systemctl enable --now ssh-remote@home
```

Uses `EnvironmentFile=/etc/ssh-remote/ssh-remote.%i` (here: `ssh-remote.home`).

### OpenRC

```sh
ln -s /etc/init.d/ssh-remote /etc/init.d/ssh-remote.home
# Provide the same variables via OpenRC conf, e.g. /etc/conf.d/ssh-remote.home
rc-update add ssh-remote.home default
rc-service ssh-remote.home start
```

OpenRC does not read `/etc/ssh-remote/ssh-remote.<name>` automatically; put
the variables in `/etc/conf.d/ssh-remote.<name>` (same names as the example).

## Security

- Host keys are verified via `/etc/ssh-remote/known_hosts`. Do not disable
  `StrictHostKeyChecking` on untrusted networks.
- Keep the identity file mode `0600` and owned by the user that runs the
  service (typically root).
- The remote account needs permission for reverse forwarding
  (`AllowTcpForwarding`, and often `GatewayPorts` on the bounce host if the
  forwarded port must be reachable externally).

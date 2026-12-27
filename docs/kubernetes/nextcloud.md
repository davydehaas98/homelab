# Nextcloud

Source: [`kubernetes/home/nextcloud/`](https://github.com/davydehaas98/homelab/tree/main/kubernetes/home/nextcloud)

Files, calendar and contacts at <https://nextcloud.davydehaas.dev>. The official chart, with the pieces it needs next
to it:

- `database` in `values.yaml`: PostgreSQL run by CloudNativePG (deploy `cloudnative-pg` first), on a ZFS volume of its own.
  CloudNativePG creates the Secret `nextcloud-database-app`, which the chart reads.
- `valkey` in `values.yaml`: the cache and file locking, without storage.
- `templates/nextcloud-credentials.yaml`: Secret `nextcloud-credentials`, keys `username` and `password` of the admin.
  Seal it with [`scripts/seal-secret.sh`](https://github.com/davydehaas98/homelab/blob/main/scripts/seal-secret.sh).

The code and config are on one ZFS volume and the files of the users on another. Nextcloud upgrades one major
version at a time, so to bring over an existing install, start with the image tag of that install and upgrade from there.

It is reachable from the internet for its share links, so three things limit a hole in PHP: the image has a
digest, so Renovate also merges a rebuild of the same tag, PHP's JIT is off, and `templates/network-policy.yaml` keeps it
away from the other apps and the home network. An app that has to reach something at home needs a rule there.

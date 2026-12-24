# Velero

Source: [`kubernetes/storage/velero/`](https://github.com/davydehaas98/homelab/tree/main/kubernetes/storage/velero)

Backs up cluster resources and volumes daily at 02:00 UTC (kept 7 days) to the `velero` bucket on SeaweedFS, whose data
is on `tank`. Each volume gets a CSI snapshot, which a data mover pod copies to the bucket with Kopia before the snapshot
is removed, so every file in a volume is from the same moment. A new volume is included without any setting.

Left out are the namespaces in `excludedNamespaces` in `values.yaml`, whose data is not worth keeping or is the bucket
itself, and claims with the label `velero.io/exclude-from-backup: "true"`: the media, the Immich library, the Jellyfin
metadata and the Plex cache. A pod with the annotation `backup.velero.io/backup-volumes` would get a copy of its live
files instead of a snapshot, so don't set it.

The CloudNativePG databases also have their own backups, see [`storage/cloudnative-pg`](cloudnative-pg.md).

## Restore check

`Completed` only says the backup was written, so restore a volume from the last nightly backup every three months, and
after a change to Velero, its plugin or the schedule:

1. Make a namespace for the test and a `Restore` of that backup with only `persistentvolumeclaims`, a `labelSelector` for
   one small app, and a `namespaceMapping` to the test namespace. The real app keeps running.
2. Start a pod there that mounts the claim, on `midgard-0` with its toleration; the data only comes once a pod uses it.
3. The `Restore` must be `Completed`. Compare the files with those of the app, and run `PRAGMA integrity_check` on an
   SQLite database.
4. Delete the `Restore`, the namespace, and the volume's PV and `ZFSVolume`, which stay behind otherwise. Take their name
   from the claim first, as real volumes can be named `pvc-*` too.

## Repository password

Kopia encrypts the volume backups with the password in `templates/velero-repo-credentials.yaml`, which is in 1Password.
Velero can't change it for existing backups: with a new password, delete the backups, their `BackupRepository` objects
and the data in the bucket first.

## Off-site copy

`templates/offsite-backup.yaml` copies the buckets `velero`, `cnpg` and `talos-backup` to the S3 bucket
`davydehaas-homelab-backup` daily at 04:00 UTC, with `rclone crypt`. The bucket and its user are in
[`terraform/aws-bootstrap`](../terraform/aws-bootstrap.md); old versions are kept 7 days, and those of the photos for good. With the
[photos of Immich](immich.md#backups), it is what survives losing `tank`, and it needs the encryption password and salt, which are in 1Password.

Make an access key for the IAM user `homelab-backup` and two random values in 1Password, then seal them from the
repository root:

```shell
read -r -p 'Access key ID: ' id
read -r -s -p 'Secret access key: ' key && echo
read -r -s -p 'Encryption password: ' password && echo
read -r -s -p 'Salt: ' salt && echo
printf '%s\n' "$id" "$key" "$password" "$salt" |
  jq -Rn '[inputs] | {apiVersion: "v1", kind: "Secret", type: "Opaque",
    metadata: {name: "offsite-backup-credentials", namespace: "velero"},
    stringData: {"access-key-id": .[0], "secret-access-key": .[1], password: .[2], salt: .[3]}}' |
  kubeseal --controller-namespace kube-system --controller-name sealed-secrets-controller --format yaml \
    > kubernetes/storage/velero/templates/offsite-backup-credentials.yaml
unset id key password salt
```

Restore: with the same `rclone` settings as the CronJob, `rclone copy crypt:<bucket> seaweedfs:<bucket>`, then restore
as usual.

`templates/velero-credentials.yaml` holds the `velero` identity of SeaweedFS and is sealed together with SeaweedFS's
config, see the [SeaweedFS docs](seaweedfs.md#credentials). That rotates the Loki credentials too: restart
SeaweedFS first, then Loki, after the three Secrets are applied.

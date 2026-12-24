# Immich

Source: [`kubernetes/home/immich/`](https://github.com/davydehaas98/homelab/tree/main/kubernetes/home/immich)

Photos at <https://immich.davydehaas.dev>, with Immich's own login.

| Part             | Runs on       | Data                                                              |
| ---------------- | ------------- | ----------------------------------------------------------------- |
| Server           | `midgard-0`   | The library on `tank`                                             |
| Database         | `midgard-0`   | PostgreSQL with VectorChord on `fast`, run by CloudNativePG       |
| Machine learning | `jotunheim-3` | None; kept off the control plane, as its long jobs would slow etcd |
| Valkey           | any node      | None; queued jobs are lost when it restarts                       |

## Backups

The database has [its own backups](cloudnative-pg.md). Velero leaves out the library; instead
`templates/photo-backup.yaml` copies the originals (`library` and `upload`) daily at 04:30 UTC to
`davydehaas-homelab-backup`, encrypted with `rclone crypt` and stored in Glacier Deep Archive. It only adds files, so
a photo deleted in Immich stays there, and one deleted or overwritten in the bucket stays as an old version. Thumbnails and encoded video are not copied, as Immich makes them again.

## Restoring the photos

Deep Archive files must be thawed first, which takes up to 48 hours, costs money and needs an AWS administrator, as the
backup's user may not do it. With the `rclone` settings of the CronJob and the administrator's credentials:

```shell
dir=$(rclone cryptdecode --reverse crypt: immich | awk '{print $NF}')
rclone backend restore "aws:davydehaas-homelab-backup/$dir" -o priority=Bulk -o lifetime=14
rclone copy crypt:immich <library>   # once thawed
```

Then restore the database from the same time or later.

## Upgrading

Keep the tags of the server and machine learning equal, and read the release notes first. The VectorChord image in
`values.yaml` has to match the PostgreSQL major version.

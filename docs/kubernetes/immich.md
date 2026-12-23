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

The database has [its own backups](cloudnative-pg.md). **The photo library has none**: Velero leaves it out, and the
RAIDZ1 pool only survives one failed disk.

## Upgrading

Keep the tags of the server and machine learning equal, and read the release notes first. The VectorChord image in
`templates/database.yaml` has to match the PostgreSQL major version.

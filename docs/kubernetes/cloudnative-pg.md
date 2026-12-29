# CloudNativePG

Source: [`kubernetes/storage/cloudnative-pg/`](https://github.com/davydehaas98/homelab/tree/main/kubernetes/storage/cloudnative-pg)

PostgreSQL for AirTrail, Authentik, Immich and Nextcloud: the operator, and the Barman Cloud plugin that backs up its databases to the bucket `cnpg` on SeaweedFS. The plugin runs
next to the operator; its certificates come from cert-manager.

An app gets its database from the template [`app.database`](app-chart.md#other-templates): the Cluster with the plugin,
an ObjectStore and a ScheduledBackup. The ObjectStore reads the Secret `database-backup-credentials`, which
kubernetes-replicator copies from `templates/database-backup-credentials.yaml` here; a new database adds its namespace to
the annotation there. The Cluster's pod
then gets a sidecar that archives the WAL continuously and takes a base backup nightly, kept 14 days, so a database can
be restored to any moment in that time. The credentials are made in the [SeaweedFS docs](seaweedfs.md#credentials).

If archiving fails, the WAL stays on the database's own volume until that fills up, so check `ContinuousArchiving` in the
Cluster's status after a change.

To restore, make a new Cluster with `bootstrap.recovery.source` naming an entry in `externalClusters`.
Its `plugin` has the name of the old Cluster as `barmanObjectName`, and as `serverName` too unless the old one sets another.
The new Cluster can't write its own backups to the same path, so give its own `plugins` entry another `serverName`.
Immich's new Cluster also needs the `postgresql` block of the old one, for VectorChord. Vector search there needs
`vchordrq.probes` set, which Immich does itself.

## Major upgrades

A higher major version in `database.image` starts an offline `pg_upgrade` as soon as it syncs, so the app has no database meanwhile.
There is no way back but restoring a backup from before it, which loses what was written since.

1. Check that the app and its extensions support the version, `ContinuousArchiving` is true and the nightly backup completed.
2. Change `database.image` and `database.serverName` (`<app>-database-pg<major>`) in one commit.
   The upgrade restarts the WAL timeline, so the old folder would end up with a mix of both versions.
3. When the Job `<app>-database-1-major-upgrade` is done, take a backup at once: the older ones can't restore to a moment after the upgrade.
4. Run `ANALYZE` on the database.
5. Remove the old folder from the bucket once its backups are no longer needed; the retention only covers the current one.

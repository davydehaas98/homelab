# Media server

Source: [`kubernetes/media-server/media-server/`](https://github.com/davydehaas98/homelab/tree/main/kubernetes/media-server/media-server)

Seerr takes requests, Sonarr, Radarr, Lidarr and LazyLibrarian manage them, Prowlarr searches, SABnzbd downloads,
Bazarr adds subtitles, and Plex and Jellyfin play, see the [diagrams](../index.md#diagrams). This app holds the storage
they share.

The `media` claim is a `local` volume on the media disk of `midgard-0` (`/var/mnt/media`), and the `backups` claim is the
static ZFS volume `media-server-backups` on `tank`, shared by the apps for their own backups. Both are in the
`media-server` namespace. Each app has its own ZFS volume for its config, see
[`storage/zfs-localpv`](zfs-localpv.md). Velero backs up these volumes, not the media. A sync hook gives
`backups` the group 911, which the apps need to create their folder in it.

On the disk, `data/series`, `data/movies`, `data/music` and `data/books` each hold a `library` and a `downloads` folder.
Sonarr, Radarr, Lidarr and LazyLibrarian mount only their own of these at the same path under `/data`, so an import
moves the file instead of copying it, and they can't see each other's media. The init container
creates these folders, and `recycle`, from the `directories` of their mount in `extraClaims`. SABnzbd mounts all of `data` at `/data` for
the same reason. Its folders `/data/downloads/incomplete` and `/data/downloads/complete` and the `downloads` folder per
category are in its config, not in Terraform. `data/movies-4k` and `data/series-4k` are the same for Radarr 4K and
Sonarr 4K, which Plex mounts as separate libraries. Bazarr uses the paths of the `*arr` apps, Plex mounts each `library`,
and Jellyfin those of movies, series and music.

The media disk has no redundancy until a second 16T disk gets a pool, the media is copied over, and this disk is wiped
and attached as its mirror (`zpool attach`).

# devopsarr

Source: [`terraform/devopsarr/`](https://github.com/davydehaas98/homelab/tree/main/terraform/devopsarr)

Settings of Sonarr, Radarr, Lidarr and Prowlarr in the `media-server` namespace, as far as they differ from the
defaults. Settings left out here are managed in the apps' UI.

## Files

| File                | Holds                                                                              |
|---------------------|------------------------------------------------------------------------------------|
| `<app>.tf`          | The module calls; Radarr and Sonarr have one for the normal and one for the 4K app |
| `modules/<app>/`    | The settings of that app                                                           |
| `quality.tf`        | The `1080p/720p` and `2160p` profiles and the quality sizes; 4K has only `2160p`   |
| `custom_formats.tf` | Custom formats with their score per quality profile                                |
| `env.sh`            | Exports the secrets as `TF_VAR_*`, see below                                       |
| `imports.tf`        | Import blocks that adopt the settings that exist on the apps                       |

Indexers reach Sonarr, Radarr and Lidarr through the Prowlarr sync only. The Lidarr provider is behind on Lidarr's API
and crashes on its delay profile and download clients, so those stay in the UI.

## Scoring

Releases are ranked by quality first, then by the summed scores of their custom formats, then by how close their size is
to the preferred size of the quality definition. Multi Audio (below) weighs most, then surround sound, HEVC, repacks, and
last 10 bit and HDR; in the 2160p profile HDR weighs as much as Multi Audio. A score of -10000 blocks a release. Upgrades stop at the cutoff with a score of 60, which
includes the Multi Audio score below, and need a gain of at least 10. The cutoff is WEB for series and Blu-ray for
movies. Formats scored 0 are left out of a profile, as the apps drop them.

Both apps allow the original language and English. For series and movies in another language, releases with both
score 25 more, and the cutoff waits for one; for English ones every release has both.

The regexes match release and file names. Test a change against the release titles in the apps' history before
applying it.

## Applying

Only by hand, there is no CI. The SABnzbd categories `movies-4k` and `series-4k` must exist first. The state is local (`terraform.tfstate`, gitignored) and holds the secrets in plain text.
If it is lost, the import blocks adopt the settings again on the next apply.

In the dev container, with the kubeconfig mounted:

```shell
cd terraform/devopsarr
. ./env.sh
terraform init && terraform plan
```

`env.sh` reads the API keys and webhooks from the cluster. Prowlarr only returns the NZBgeek key masked, so it is the
SealedSecret `prowlarr-nzbgeek` in `media-server/prowlarr`; to change the key, seal the new one there. The providers use
the names on the private gateway, so a plan needs the home network or the VPN. As the APIs return no secrets, the first
apply after an import writes them again. A change made in the UI shows as drift in the next plan.

# Homelab

**Pipelines:**

[![Validate](https://github.com/davydehaas98/homelab/actions/workflows/validate.yaml/badge.svg?event=pull_request)](https://github.com/davydehaas98/homelab/actions/workflows/validate.yaml)<br/>
[![Terraform Cloudflare](https://github.com/davydehaas98/homelab/actions/workflows/terraform-cloudflare.yaml/badge.svg)](https://github.com/davydehaas98/homelab/actions/workflows/terraform-cloudflare.yaml)<br/>
[![Terraform OCI](https://github.com/davydehaas98/homelab/actions/workflows/terraform-oci.yaml/badge.svg)](https://github.com/davydehaas98/homelab/actions/workflows/terraform-oci.yaml)

**Versions:**

[![Talos](https://img.shields.io/badge/dynamic/yaml?url=https%3A%2F%2Fraw.githubusercontent.com%2Fdavydehaas98%2Fhomelab%2Fmain%2Fkubernetes%2Fcore%2Ftuppr%2Fvalues.yaml&query=%24.talos.image.tag&label=Talos&logo=talos)](kubernetes/core/tuppr/values.yaml)<br/>
[![Kubernetes](https://img.shields.io/badge/dynamic/yaml?url=https%3A%2F%2Fraw.githubusercontent.com%2Fdavydehaas98%2Fhomelab%2Fmain%2Fkubernetes%2Fcore%2Ftuppr%2Fvalues.yaml&query=%24.kubernetes.image.tag&label=Kubernetes&logo=kubernetes)](kubernetes/core/tuppr/values.yaml)<br/>
[![Cilium](https://img.shields.io/badge/dynamic/yaml?url=https%3A%2F%2Fraw.githubusercontent.com%2Fdavydehaas98%2Fhomelab%2Fmain%2Fkubernetes%2Fcore%2Fcilium%2FChart.yaml&query=%24.dependencies%5B0%5D.version&label=Cilium&logo=cilium)](kubernetes/core/cilium/Chart.yaml)<br/>
[![Argo CD](https://img.shields.io/badge/dynamic/toml?url=https%3A%2F%2Fraw.githubusercontent.com%2Fdavydehaas98%2Fhomelab%2Fmain%2Fmise.toml&query=%24.tools.argocd&label=Argo%20CD&logo=argo)](kubernetes/core/argocd/Chart.yaml)<br/>
[![Terraform](https://img.shields.io/badge/dynamic/toml?url=https%3A%2F%2Fraw.githubusercontent.com%2Fdavydehaas98%2Fhomelab%2Fmain%2Fmise.toml&query=%24.tools.terraform&label=Terraform&logo=terraform)](terraform/README.md)

[![License](https://img.shields.io/github/license/davydehaas98/homelab)](LICENSE)

Kubernetes cluster `yggdrasil` on Talos, with Cilium and Argo CD. Argo CD deploys `kubernetes/` from `main`.
Agent guidance is in [`AGENTS.md`](AGENTS.md).

## Layout

- `kubernetes/`: one Helm chart per app, by group, deployed by an ApplicationSet once its `argocd.yaml` has
  `deploy: true`, see [`kubernetes/README.md`](kubernetes/README.md).
- `talos/`: node configs and the bootstrap runbook, see [`talos/README.md`](talos/README.md).
- `terraform/`: Cloudflare DNS, the AWS and Oracle Cloud accounts, the arr settings (devopsarr) and the UniFi gateway,
  see [`terraform/README.md`](terraform/README.md).
- `.devcontainer/`: the CLIs from `mise.toml`, see [`.devcontainer/README.md`](.devcontainer/README.md).
- `docs/`: the diagrams below ([`docs/diagrams/`](docs/diagrams/README.md)) and manuals of the smart meter and water meter
  gateways.

## Diagrams

### Cluster

<details open>
<summary>Architecture</summary>

![Architecture](docs/diagrams/architecture.png)

</details>

<details>
<summary>Deploy</summary>

![Deploy](docs/diagrams/deploy-flow.png)

</details>

<details>
<summary>Request and login</summary>

![Request and login](docs/diagrams/login-flow.png)

</details>

<details>
<summary>Backups</summary>

![Backups](docs/diagrams/backup-flow.png)

</details>

### Media

<details>
<summary>Media stack</summary>

![Media stack](docs/diagrams/media-stack.png)

</details>

<details>
<summary>Media request</summary>

Sonarr handles series and Radarr movies; the flow is the same.

![Media request](docs/diagrams/request-flow.png)

</details>

## Apps

The apps with `deploy: true` in their `argocd.yaml`, as `kubernetes/<group>/<app>`.

### core

| App                       | Description                      |
| ------------------------- | -------------------------------- |
| argocd                    | GitOps controller                |
| cert-manager              | TLS certificates                 |
| cilium                    | CNI, Hubble                      |
| descheduler               | Evicts misplaced pods            |
| envoy-gateway             | Gateway API ingress              |
| intel-gpu-resource-driver | Intel GPU access                 |
| kubernetes-replicator     | Copies Secrets across namespaces |
| metrics-server            | Resource metrics                 |
| node-feature-discovery    | Node labels from hardware        |
| sealed-secrets            | Encrypted Secrets in git         |
| talos-backup              | etcd snapshots                   |
| tuppr                     | Talos and Kubernetes upgrades    |
| vpa                       | Resource recommendations         |

### games

| App       | Description |
| --------- | ----------- |
| factorio  | Game server |
| minecraft | Game server |

### home

| App              | Description     |
| ---------------- | --------------- |
| actual-budget    | Budgeting       |
| airtrail         | Flight log      |
| home-assistant   | Home automation |
| immich           | Photos          |
| memos            | Notes           |
| mosquitto        | MQTT broker     |
| nextcloud        | Files and sync  |
| personal-website | Website         |
| zigbee2mqtt      | Zigbee bridge   |

### media-server

| App           | Description                  |
| ------------- | ---------------------------- |
| bazarr        | Subtitles                    |
| dispatcharr   | IPTV tuner                   |
| jellyfin      | Media server                 |
| lazylibrarian | Books                        |
| lidarr        | Music                        |
| media-server  | Namespace and shared volumes |
| plex          | Media server                 |
| prowlarr      | Indexers                     |
| radarr        | Movies                       |
| sabnzbd       | Usenet downloader            |
| seerr         | Requests                     |
| sonarr        | Series                       |
| tautulli      | Plex monitoring              |
| tracearr      | Playback monitoring          |

### monitoring

| App                   | Description                 |
| --------------------- | --------------------------- |
| fluent-bit            | Log shipper                 |
| grafana               | Dashboards                  |
| grafana-dashboards    | Dashboards as ConfigMaps    |
| grafana-mcp           | Grafana MCP server          |
| loki                  | Log storage                 |
| node-problem-detector | Kernel and hardware reports |
| prometheus            | Metrics and alerts          |
| prometheus-crd        | Prometheus Operator CRDs    |

### security

| App             | Description              |
| --------------- | ------------------------ |
| authentik       | Identity provider (OIDC) |
| kyverno         | Policy engine            |
| policy-reporter | Policy report UI         |
| trivy-operator  | Vulnerability scans      |

### storage

| App                 | Description                        |
| ------------------- | ---------------------------------- |
| cloudnative-pg      | PostgreSQL operator and backups    |
| seaweedfs           | S3 storage                         |
| snapshot-controller | Volume snapshots                   |
| velero              | Backups of resources and volumes   |
| zfs-localpv         | ZFS volumes (default StorageClass) |

### tools

| App          | Description          |
| ------------ | -------------------- |
| adguard-home | DNS filtering        |
| gatus        | Status page          |
| headlamp     | Kubernetes dashboard |
| homepage     | Start page           |
| it-tools     | Developer utilities  |
| ntfy         | Push notifications   |
| omni-tools   | Everyday utilities   |

## Hardware

|         | Storage node (`midgard-0`)              | 4x Turing RK1 (Turing Pi 2)      | Raspberry Pi 4 (`vanaheim-0`)     |
| ------- | --------------------------------------- | -------------------------------- | --------------------------------- |
| CPU     | Intel i5 10600K (6 cores, amd64)        | Rockchip RK3588 (8 cores, arm64) | Broadcom BCM2711 (4 cores, arm64) |
| RAM     | 2x 16 GB DDR4                           | 16 GB LPDDR4                     | 8 GB LPDDR4                       |
| Storage | 128 GB SSD, 500 GB NVMe, 3x 4 TB, 16 TB | eMMC                             | 128 GB SD card                    |
| OS      | Talos                                   | Talos                            | Talos                             |

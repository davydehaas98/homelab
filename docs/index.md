# Homelab

Kubernetes cluster `yggdrasil` on Talos, with Cilium and Argo CD. Argo CD deploys `kubernetes/` from `main`.

## Layout

- `kubernetes/`: one Helm chart per app, by group, deployed by an ApplicationSet once its `argocd.yaml` has
  `deploy: true`, see [Kubernetes](kubernetes/index.md).
- `talos/`: node configs and the bootstrap runbook, see [Talos](talos.md).
- `terraform/`: Cloudflare DNS, the AWS and Oracle Cloud accounts, the arr settings (devopsarr) and the UniFi gateway,
  see [Terraform](terraform/index.md).
- `.devcontainer/`: the CLIs from `mise.toml`, see [Dev container](dev-container.md).
- `scripts/`: validating, debugging, sealing Secrets and building this site.
- `docs/`: this site, with the [diagrams](diagrams/index.md) below.
- `manuals/`: of the smart meter and water meter gateways.

## Hardware

|         | Storage node (`midgard-0`)              | 4x Turing RK1 (Turing Pi 2)      | Raspberry Pi 4 (`vanaheim-0`)     |
| ------- | --------------------------------------- | -------------------------------- | --------------------------------- |
| CPU     | Intel i5 10600K (6 cores, amd64)        | Rockchip RK3588 (8 cores, arm64) | Broadcom BCM2711 (4 cores, arm64) |
| RAM     | 2x 16 GB DDR4                           | 16 GB LPDDR4                     | 8 GB LPDDR4                       |
| Storage | 128 GB SSD, 500 GB NVMe, 3x 4 TB, 16 TB | eMMC                             | 128 GB SD card                    |
| OS      | Talos                                   | Talos                            | Talos                             |

## Diagrams

### Cluster

<details open markdown>
<summary>Architecture</summary>

![Architecture](diagrams/architecture.png)

</details>

<details markdown>
<summary>Deploy</summary>

![Deploy](diagrams/deploy-flow.png)

</details>

<details markdown>
<summary>Request and login</summary>

![Request and login](diagrams/login-flow.png)

</details>

<details markdown>
<summary>Backups</summary>

![Backups](diagrams/backup-flow.png)

</details>

### Media

<details markdown>
<summary>Media stack</summary>

![Media stack](diagrams/media-stack.png)

</details>

<details markdown>
<summary>Media request</summary>

Sonarr handles series and Radarr movies; the flow is the same.

![Media request](diagrams/request-flow.png)

</details>

# AGENTS.md

Guidance for AI coding agents in this repository.

GitOps repo for the homelab cluster `yggdrasil`: Talos on 4x Turing RK1 nodes (`jotunheim-0`–`3`, arm64), the
storage node `midgard-0` (amd64) and the Raspberry Pi `vanaheim-0`, Cilium, and Argo CD syncing `kubernetes/` from
`main`. A merge to `main` is a deployment.

## Docs

Documentation is in `docs/`, published to GitHub Pages; add no READMEs next to the code. `scripts/docs.sh` builds the
site and lists the deployed apps from the `description` in each `argocd.yaml`.
Before changing an app, read its page `docs/kubernetes/<app>.md`, if it has one.

## Apps

- The ApplicationSet in `kubernetes/core/argocd/templates/applicationset.yaml` makes one Application per
  `kubernetes/<group>/<app>/argocd.yaml` with `deploy: true`. A directory without it is not deployed. `deploy: false`
  or removing the file leaves the workloads running, as the Applications have no finalizer.
- The namespace is the app name unless `namespace:` is set in `argocd.yaml`. Its other keys are in
  `docs/kubernetes/index.md`; `autoSync: false` turns off automated sync (manual sync only), as for `cilium`.
- Each app is a wrapper chart: the upstream chart as a dependency, its overrides in `values.yaml`, and extra
  manifests in `templates/`. Single-container apps use the library chart `kubernetes/_library/app` instead and
  only set values (`docs/kubernetes/app-chart.md`). New apps start from a copy of `kubernetes/_base/`, following the `add-app` skill.
- Images must publish the architecture of their node: amd64 for an app with a volume, which runs on `midgard-0`, and
  arm64 for the rest, which run on the RK1 nodes.
- Scripts go in their own `.sh` file (`files/` of the app, mounted from a ConfigMap), not in YAML.
- YAML style: `image` and `replicas` first in the values of an app, `resources` with `limits` before `requests` and
  keys alphabetical, memory in `Mi` below 1Gi and `Gi` from there, double quotes, indented sequences. Templates are not
  linted, so keep to it there too.

## Secrets

- Commit secrets only as SealedSecrets (controller `sealed-secrets-controller` in `kube-system`), never plaintext.
  Seal from stdin and never print values. To add keys, merge them into the live Secret and re-seal, as a
  SealedSecret is bound to its name and namespace.
- `talos/gen/` and `talos/talosconfig` hold cluster secrets and stay gitignored; don't search them. Client configs
  are `~/.talos/config` and `~/.kube/config`, outside the repo.

## How the pieces connect

- **Network.** The nodes are on the Servers VLAN (`192.168.10.0/24`, untagged: the Turing Pi's switch drops VLAN tags),
  apart from the clients on the LAN; the control plane is `jotunheim-0`, `midgard-0` and `vanaheim-0`, one per machine,
  behind the VIP `192.168.10.10`. LoadBalancer addresses come from `192.168.200.0/24`, routed by BGP to the gateway
  (`terraform/unifi/bgp.conf`). The gateway only port-forwards to an address in one of its own networks, so a forwarded
  service also needs an L2 address on the Servers VLAN. The smart devices are on the isolated IoT VLAN
  (`192.168.15.0/24`); only `midgard-0` and the LAN reach them, and they only reach Mosquitto on `midgard-0`
  (`terraform/unifi/firewall.tf`).
- **Traffic.** The UniFi gateway forwards 80, 443 and UDP 443 to the Envoy Gateway's L2 address (`192.168.10.56`), the
  entry point; the home network reaches it on `192.168.200.56`. The old domain `davydehaas.nl` serves the website
  and Plex, and redirects other names to `davydehaas.dev` (`nlRedirects` in `kubernetes/core/envoy-gateway/values.yaml`); its DNS is a
  wildcard. Publish an app with an `HTTPRoute` on Gateway `envoy-gateway` (`sectionName: web-https`), no Ingress. Every
  hostname needs a DNS record in `terraform/cloudflare/davydehaas.dev/dns_record.tf`: `kubernetes_apps`, or
  `kubernetes_aliases` for `route.aliases`. Tools only for the home network go on Gateway
  `envoy-gateway-private` (`192.168.200.61`, not forwarded) under `*.mcp.davydehaas.dev`, and APIs under
  `*.lan.davydehaas.dev` with `oidc.privateHostname` of the library chart, each with a record in
  `kubernetes_private_apps`. The public gateway does not see real client addresses, so do not restrict by source address
  there.
- **Logins.** Authentik, through a gateway `SecurityPolicy`, the app's native OIDC, or the app's own login. Adding
  a client is in `docs/kubernetes/authentik.md`. Ship the sealed credentials in the same commit as the
  policy: a policy without its Secret breaks the route.
- **Storage.** Volumes are ZFS datasets on `midgard-0`, see `docs/kubernetes/zfs-localpv.md`: StorageClass
  `zfs-fast` (default, NVMe) or `zfs-tank` (RAIDZ1, for large files). A pod with such a volume can only run there and
  must tolerate its taint, which the library chart does. The media is a `local` volume on the same node. The RK1 nodes
  have no usable data disk, so node-local storage there (Longhorn) is not an option.
- **Network policies.** Databases, caches and SeaweedFS only take connections from their own clients, through a
  `NetworkPolicy` in the templates of the app. A new client of one needs a rule there; Hubble shows what Cilium drops.
- **Monitoring.** Prometheus picks up ServiceMonitors and PodMonitors from all namespaces. Its CRDs come from the
  `prometheus-crd` app, which must match the operator version; Renovate bumps both in one PR. Grafana only reads
  dashboard ConfigMaps from its own namespace. Querying Prometheus, Alertmanager and Loki:
  `docs/kubernetes/prometheus.md`.
- **Sync.** Apps with `serverSideApply: true` also get the `ServerSideDiff` annotation, so defaults the API server
  adds don't show as `OutOfSync`.

## Validating

CLI versions are pinned in `mise.toml`, and the dev container (`.devcontainer/`) has them. Always run the CLIs in the
dev container, never on the host, which may lack them or have other versions; from the host,
`podman exec -w /workspaces/homelab homelab-dev <command>`. Validate before pushing with
`sh scripts/validate.sh [-t] <group>/<app> ...` (there are no other tests: yamllint on the plain YAML, see
`.yamllint`, shellcheck and actionlint, and per app the dependencies, lint, a render with a Namespace and the
architectures of its images; `-t` adds the Terraform). The `validate` workflow runs it on the apps a pull request
changes, always with `-t`. Renovate bumps chart, image and tool versions, also images in an app's `templates/`, and
automerges patch and digest updates only when it passes.
`scripts/render-diff.sh` shows what a change does to an app's manifests, `scripts/debug-app.sh` debugs an app and
`scripts/seal-secret.sh` seals a Secret.

Library charts only render through an app that uses them, so after changing `_library/app`, validate every app that
depends on it. `kubectl apply --dry-run=server -f -` checks a render against the cluster.

Terraform without credentials: `terraform init -backend=false && terraform validate && terraform fmt -check`. CI
applies both `cloudflare/` stacks, `aws/` and `oci/` on a merge to `main`, and `aws-bootstrap/`, `devopsarr/`, `oci-bootstrap/`
and `unifi/` are applied by hand, see `docs/terraform/index.md`. Never commit `*.tfvars` or state.

## Talos

Run the scripts from `talos/`; `docs/talos.md` is the runbook. A node config is `talosctl gen config` plus
`<board>/nodes/<node>.yaml`, `patches/cluster.yaml` and, for the control plane, `patches/controlplane.yaml`.
`talosctl` in `mise.toml` must equal the Talos version on the nodes.

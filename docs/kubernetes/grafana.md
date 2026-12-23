# Grafana

Source: [`kubernetes/monitoring/grafana/`](https://github.com/davydehaas98/homelab/tree/main/kubernetes/monitoring/grafana)

Dashboards at <https://grafana.davydehaas.dev> over [Prometheus](prometheus.md), [Loki](loki.md) and Alertmanager.
Dashboards are read from ConfigMaps in its own namespace only.

Sealed with [`scripts/seal-secret.sh`](https://github.com/davydehaas98/homelab/blob/main/scripts/seal-secret.sh):

- `templates/grafana-credentials.yaml`: Secret `grafana-credentials`, keys `admin-user` and `admin-password`.
- `templates/grafana-oidc-credentials.yaml`: Secret `grafana-oidc-credentials`, keys `client-id` and `client-secret`
  of the Authentik client `grafana`, see the [Authentik docs](authentik.md#oidc-clients).

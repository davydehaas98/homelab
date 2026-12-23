# Prometheus

Source: [`kubernetes/monitoring/prometheus/`](https://github.com/davydehaas98/homelab/tree/main/kubernetes/monitoring/prometheus)

Collects the metrics and, with Alertmanager, sends the alerts to Discord and [ntfy](ntfy.md). The always-firing
`Watchdog` goes to AWS instead, which mails when it stops, see [`terraform/aws`](../terraform/aws.md).

Prometheus keeps 14 days. Without a port-forward, `kubectl get --raw` reaches it and Alertmanager through the API
server proxy, under `/api/v1/namespaces/prometheus/services/<service>:<port>/proxy/`:

- Prometheus: `prometheus-kube-prometheus-prometheus:9090`, then `api/v1/query?query=...`. Past alerts are the series
  `ALERTS` (`alertstate` firing or pending); a sum over time counts samples per series, not minutes.
- Alertmanager: `prometheus-kube-prometheus-alertmanager:9093`, then `api/v2/alerts` for the active alerts. Its send
  errors are in the logs of its pod.

Kubernetes events are kept for about an hour; older ones are only in the metrics and Loki
(`loki.loki.svc.cluster.local:3100`).

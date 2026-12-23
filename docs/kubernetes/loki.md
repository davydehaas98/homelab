# Loki

Source: [`kubernetes/monitoring/loki/`](https://github.com/davydehaas98/homelab/tree/main/kubernetes/monitoring/loki)

The logs of the cluster, sent by Fluent Bit on every node and kept 30 days on [SeaweedFS](seaweedfs.md). Search them in
[Grafana](grafana.md).

`templates/loki-s3-credentials.yaml` holds the `loki` identity of SeaweedFS. It is sealed together with SeaweedFS's
config, see the [SeaweedFS docs](seaweedfs.md#credentials).

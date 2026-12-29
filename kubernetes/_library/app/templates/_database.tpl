{{/*
The app's PostgreSQL, from `database` in its values: a CloudNativePG Cluster `<app>-database`, its backups with the Barman
Cloud plugin (kubernetes/storage/cloudnative-pg), and a NetworkPolicy. Also for a chart that only uses this template.
*/}}
{{- define "app.database" -}}
{{- $db := .Values.database -}}
{{- $cluster := printf "%s-database" .Chart.Name -}}
{{- $name := $db.name | default .Chart.Name -}}
{{- $suspended := eq (toString .Values.suspend) "true" -}}
apiVersion: postgresql.cnpg.io/v1
kind: Cluster
metadata:
  name: {{ $cluster }}
  annotations:
    # Hibernates while the app is suspended
    cnpg.io/hibernation: {{ ternary "on" "off" $suspended | quote }}
spec:
  instances: {{ $db.instances | default 1 }}
  # All instances run on midgard-0, where the volumes are, so a budget would block its drain
  enablePDB: false
  # Don't wait for the apps to disconnect, as they never do. Older Clusters have the former default of 180 stored
  smartShutdownTimeout: 0
  plugins:
    - name: barman-cloud.cloudnative-pg.io
      isWALArchiver: true
      parameters:
        barmanObjectName: {{ $cluster }}
        {{- with $db.serverName }}
        serverName: {{ . }}
        {{- end }}
  affinity:
    tolerations:
      - key: davydehaas.dev/dedicated
        operator: Equal
        value: storage
        effect: NoSchedule
  resources:
    {{- toYaml $db.resources | nindent 4 }}
  imageName: {{ $db.image }}
  bootstrap:
    initdb:
      database: {{ $name }}
      owner: {{ $name }}
  storage:
    size: {{ $db.size }}
    pvcTemplate:
      accessModes:
        - ReadWriteOnce
      storageClassName: zfs-fast
      {{- with $db.volumeName }}
      volumeName: {{ . }}
      {{- end }}
      resources:
        requests:
          storage: {{ $db.size }}
  {{- with $db.postgresql }}
  postgresql:
    {{- toYaml . | nindent 4 }}
  {{- end }}
---
apiVersion: v1
kind: Secret
metadata:
  name: database-backup-credentials
  annotations:
    replicator.v1.mittwald.de/replicate-from: "cnpg-system/database-backup-credentials"
type: Opaque
---
apiVersion: barmancloud.cnpg.io/v1
kind: ObjectStore
metadata:
  name: {{ $cluster }}
spec:
  retentionPolicy: 14d
  configuration:
    destinationPath: s3://cnpg/
    endpointURL: http://seaweedfs-all-in-one.seaweedfs:8333
    s3Credentials:
      accessKeyId:
        name: database-backup-credentials
        key: ACCESS_KEY_ID
      secretAccessKey:
        name: database-backup-credentials
        key: ACCESS_SECRET_KEY
    data:
      compression: gzip
    wal:
      compression: gzip
  instanceSidecarConfiguration:
    resources:
      limits:
        memory: 256Mi
      requests:
        cpu: 10m
        memory: 64Mi
---
apiVersion: postgresql.cnpg.io/v1
kind: ScheduledBackup
metadata:
  name: {{ $cluster }}
spec:
  # 00:30 UTC, with seconds first
  schedule: "0 30 0 * * *"
  immediate: true
  # A hibernated database has no pod to back up
  suspend: {{ $suspended }}
  backupOwnerReference: self
  method: plugin
  pluginConfiguration:
    name: barman-cloud.cloudnative-pg.io
  cluster:
    name: {{ $cluster }}
---
# Only the pods of this namespace, the CloudNativePG operator and Prometheus (metrics) reach the database
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: {{ $cluster }}
spec:
  podSelector:
    matchLabels:
      cnpg.io/cluster: {{ $cluster }}
  policyTypes:
    - Ingress
  ingress:
    - from:
        - podSelector: {}
    - from:
        - namespaceSelector:
            matchLabels:
              kubernetes.io/metadata.name: cnpg-system
      ports:
        - port: 8000
    - from:
        - namespaceSelector:
            matchLabels:
              kubernetes.io/metadata.name: prometheus
      ports:
        - port: 9187
{{- end -}}

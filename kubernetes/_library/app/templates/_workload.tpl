{{/*
A StatefulSet by default: it stops the old pod before it starts the new one, so a disk that only one pod may mount is
never mounted twice. An app without a volume can set `kind: Deployment` for rolling updates.
*/}}
{{- define "app.workload" -}}
{{- $kind := .Values.kind | default "StatefulSet" -}}
{{- if and (eq $kind "Deployment") .Values.persistence }}
{{- fail "kind: Deployment needs an app without persistence, as a new pod would start before the old one stops" }}
{{- end -}}
apiVersion: apps/v1
kind: {{ $kind }}
metadata:
  name: {{ template "app.fullname" . }}
  labels:
    {{- include "app.labels" . | nindent 4 }}
spec:
  revisionHistoryLimit: 0
  replicas: {{ include "app.replicas" . }}
  selector:
    matchLabels:
      {{- include "app.selectorLabels" . | nindent 6 }}
  template:
    metadata:
      {{- $checksums := include "app.configChecksums" . | trim }}
      {{- with $checksums }}
      annotations:
        {{- . | nindent 8 }}
      {{- end }}
      labels:
        {{- include "app.selectorLabels" . | nindent 8 }}
    spec:
      {{- with .Values.nodeSelector }}
      nodeSelector:
        {{- toYaml . | nindent 8 }}
      {{- end }}
      {{- if or .Values.persistence .Values.media .Values.backups }}
      tolerations:
        - key: davydehaas.dev/dedicated
          operator: Equal
          value: storage
          effect: NoSchedule
      {{- end }}
      {{- with .Values.serviceAccountName }}
      serviceAccountName: {{ . }}
      {{- end }}
      {{- if .Values.hostNetwork }}
      hostNetwork: true
      # Keeps cluster names working on the host network
      dnsPolicy: ClusterFirstWithHostNet
      {{- end }}
      securityContext: {{ toYaml (merge (deepCopy (.Values.podSecurityContext | default dict)) (dict "seccompProfile" (dict "type" "RuntimeDefault"))) | nindent 8 }}
      {{- if .Values.gpu }}
      resourceClaims:
        - name: gpu
          resourceClaimTemplateName: {{ template "app.fullname" . }}-gpu
      {{- end }}
      {{- $mediaMounts := (.Values.media | default dict).mounts }}
      {{- if or $mediaMounts .Values.initContainers }}
      initContainers:
        {{- with $mediaMounts }}
        # kubelet creates a missing subPath as root, so the owner of the media creates them first
        - name: media-dirs
          image: "{{ $.Values.image.repository }}:{{ $.Values.image.tag }}"
          command:
            - sh
            - -c
            - umask 002 && mkdir -p{{ range $mount := . }} /media/{{ $mount.subPath }}{{ range $mount.directories }} /media/{{ $mount.subPath }}/{{ . }}{{ end }}{{ end }}
          securityContext:
            allowPrivilegeEscalation: false
            capabilities:
              drop:
                - ALL
            runAsGroup: 911
            runAsNonRoot: true
            runAsUser: 911
          volumeMounts:
            - mountPath: /media
              name: media
        {{- end }}
        {{- with .Values.initContainers }}
        {{- toYaml . | nindent 8 }}
        {{- end }}
      {{- end }}
      containers:
        - name: {{ template "app.name" . }}
          image: "{{ .Values.image.repository }}:{{ .Values.image.tag }}"
          {{- with .Values.args }}
          args:
            {{- toYaml . | nindent 12 }}
          {{- end }}
          env:
            {{- range $name, $value := merge (deepCopy (.Values.env | default dict)) (dict "TZ" "UTC") }}
            - name: {{ $name }}
              {{- if kindIs "map" $value }}
              valueFrom:
                {{- toYaml $value | nindent 16 }}
              {{- else }}
              value: {{ $value | toString | quote }}
              {{- end }}
            {{- end }}
          {{- with .Values.envFrom }}
          envFrom:
            {{- toYaml . | nindent 12 }}
          {{- end }}
          ports:
            - name: http
              containerPort: {{ .Values.port }}
              {{- with .Values.hostPort }}
              hostPort: {{ . }}
              {{- end }}
              protocol: {{ .Values.protocol | default "TCP" }}
            {{- with .Values.metricsPort }}
            - name: metrics
              containerPort: {{ . }}
              protocol: TCP
            {{- end }}
          {{- $resources := deepCopy (.Values.resources | default dict) }}
          {{- if .Values.gpu }}
          {{- $_ := set $resources "claims" (list (dict "name" "gpu")) }}
          {{- end }}
          resources: {{ toYaml $resources | nindent 12 }}
          securityContext: {{ toYaml (merge (deepCopy (.Values.securityContext | default dict)) (dict "allowPrivilegeEscalation" false)) | nindent 12 }}
          {{- $probe := .Values.probe | default (dict "httpGet" (dict "path" "/" "port" "http")) }}
          # Migrations on a first start can take minutes
          startupProbe: {{ toYaml (merge (deepCopy $probe) (dict "periodSeconds" 10 "failureThreshold" 90)) | nindent 12 }}
          livenessProbe: {{ toYaml $probe | nindent 12 }}
          readinessProbe: {{ toYaml $probe | nindent 12 }}
          volumeMounts:
            {{- if .Values.persistence }}
            - mountPath: {{ .Values.persistence.mountPath | default "/config" }}
              name: config
            {{- end }}
            {{- with (.Values.media | default dict).mounts }}
            {{- range . }}
            - mountPath: {{ .mountPath }}
              name: media
              subPath: {{ .subPath }}
              {{- if .readOnly }}
              readOnly: true
              {{- end }}
            {{- end }}
            {{- end }}
            {{- range .Values.emptyDirs }}
            - mountPath: {{ .mountPath }}
              name: {{ .name }}
            {{- end }}
            {{- range $f := .Values.configFiles }}
            {{- range $key := ($f.keys | default (keys (include "app.configData" (dict "root" $ "entry" $f) | fromJson) | sortAlpha)) }}
            - mountPath: {{ $f.mountPath }}/{{ $key }}
              name: files-{{ $f.name }}
              subPath: {{ $key }}
              readOnly: true
            {{- end }}
            {{- end }}
            {{- with .Values.backups }}
            - mountPath: {{ .mountPath | default "/config/Backups" }}
              name: backups
              subPath: {{ .subPath }}
            {{- end }}
            {{- range $claim := .Values.extraClaims }}
            {{- range .mounts }}
            - mountPath: {{ .mountPath | quote }}
              name: {{ $claim.name }}
              subPath: {{ .subPath | quote }}
            {{- end }}
            {{- end }}
      volumes:
        {{- if .Values.persistence }}
        - name: config
          persistentVolumeClaim:
            claimName: {{ template "app.fullname" . }}-config
        {{- end }}
        {{- if (.Values.media | default dict).mounts }}
        - name: media
          persistentVolumeClaim:
            claimName: {{ .Values.media.claimName }}
        {{- end }}
        {{- with .Values.backups }}
        - name: backups
          persistentVolumeClaim:
            claimName: {{ .claimName }}
        {{- end }}
        {{- range .Values.extraClaims }}
        - name: {{ .name }}
          persistentVolumeClaim:
            claimName: {{ .name }}
        {{- end }}
        {{- range .Values.emptyDirs }}
        - name: {{ .name }}
          emptyDir: {{ toYaml (omit . "name" "mountPath") | nindent 12 }}
        {{- end }}
        {{- range .Values.configFiles }}
        - name: files-{{ .name }}
          {{- if .secret }}
          secret:
            secretName: {{ .secret }}
            {{- with .defaultMode }}
            defaultMode: {{ . }}
            {{- end }}
          {{- else }}
          configMap:
            name: {{ template "app.fullname" $ }}-{{ .name }}
            {{- with .defaultMode }}
            defaultMode: {{ . }}
            {{- end }}
          {{- end }}
        {{- end }}
{{- end -}}

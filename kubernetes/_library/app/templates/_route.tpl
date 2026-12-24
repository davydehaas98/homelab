{{- define "app.route" -}}
{{- /* How the route is protected, for the Kyverno policy `require-route-login` */ -}}
{{- $auth := "" -}}
{{- if include "app.oidcEnabled" . -}}
{{- $auth = "gateway" -}}
{{- else -}}
{{- $auth = .Values.route.auth | default "" -}}
{{- end }}
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  annotations:
    link.argocd.argoproj.io/external-link: https://{{ first .Values.route.hostnames }}
    {{- with $auth }}
    davydehaas.dev/auth: {{ . }}
    {{- end }}
  name: {{ template "app.fullname" . }}
  labels:
    {{- include "app.labels" . | nindent 4 }}
spec:
  parentRefs:
    {{- include "app.parentRefs" . | nindent 4 }}
  hostnames:
    {{- toYaml .Values.route.hostnames | nindent 4 }}
  rules:
    - backendRefs:
        - name: {{ template "app.fullname" . }}
          port: {{ .Values.port }}
      {{- with .Values.route.filters }}
      filters:
        {{- toYaml . | nindent 8 }}
      {{- end }}
{{- end -}}

{{/* The Gateway of the app's routes: `route.parentRefs`, or the public one */}}
{{- define "app.parentRefs" -}}
{{- $public := list (dict "name" "envoy-gateway" "namespace" "envoy-gateway" "sectionName" "web-https") -}}
{{- toYaml (.Values.route.parentRefs | default $public) -}}
{{- end -}}

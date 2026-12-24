{{- define "app.securityPolicy" -}}
{{- include "app.gatewayLogin" (dict "name" (include "app.fullname" .) "hostname" (first .Values.route.hostnames)) -}}
{{- end -}}

{{/*
The Authentik login on the HTTPRoute `name`, with the client of that slug and its Secret `<name>-oidc-credentials`. A
chart without the other templates passes a `name` and `hostname`.
*/}}
{{- define "app.gatewayLogin" -}}
apiVersion: gateway.envoyproxy.io/v1alpha1
kind: SecurityPolicy
metadata:
  name: {{ .name }}
spec:
  targetRefs:
    - group: gateway.networking.k8s.io
      kind: HTTPRoute
      name: {{ .name }}
  oidc:
    provider:
      # Set, so a discovery fetch while Authentik restarts cannot mark the policy Invalid
      issuer: https://auth.davydehaas.dev/application/o/{{ .name }}/
      authorizationEndpoint: https://auth.davydehaas.dev/application/o/authorize/
      tokenEndpoint: https://auth.davydehaas.dev/application/o/token/
      endSessionEndpoint: https://auth.davydehaas.dev/application/o/{{ .name }}/end-session/
    clientIDRef:
      name: {{ .name }}-oidc-credentials
    clientSecret:
      name: {{ .name }}-oidc-credentials
    redirectURL: https://{{ .hostname }}/oauth2/callback
    logoutPath: /oauth2/logout
    scopes:
      - openid
      - email
      - profile
      - offline_access
{{- end -}}

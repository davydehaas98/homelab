{{- define "app.securityPolicy" -}}
{{- $oidc := .Values.oidc | default dict -}}
{{- include "app.gatewayLogin" (dict
    "name" (include "app.fullname" .)
    "hostname" (first .Values.route.hostnames)
    "slug" ($oidc.slug | default (include "app.name" .))
    "secretName" $oidc.secretName) -}}
{{- end -}}

{{/*
The Authentik login on the HTTPRoute `name`. A chart without the other templates passes a `name` and `hostname`; `slug`
and `secretName` default to `<name>` and `<name>-oidc-credentials`.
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
      issuer: https://auth.davydehaas.dev/application/o/{{ .slug | default .name }}/
      authorizationEndpoint: https://auth.davydehaas.dev/application/o/authorize/
      tokenEndpoint: https://auth.davydehaas.dev/application/o/token/
      endSessionEndpoint: https://auth.davydehaas.dev/application/o/{{ .slug | default .name }}/end-session/
    clientIDRef:
      name: {{ .secretName | default (printf "%s-oidc-credentials" .name) }}
    clientSecret:
      name: {{ .secretName | default (printf "%s-oidc-credentials" .name) }}
    redirectURL: https://{{ .hostname }}/oauth2/callback
    logoutPath: /oauth2/logout
    scopes:
      - openid
      - email
      - profile
      - offline_access
{{- end -}}

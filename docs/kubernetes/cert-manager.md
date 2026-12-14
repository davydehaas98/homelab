# cert-manager

Source: [`kubernetes/core/cert-manager/`](https://github.com/davydehaas98/homelab/tree/main/kubernetes/core/cert-manager)

`templates/secret-cloudflare-api-token.yaml` is Secret `cloudflare-api-token`, key `api-token`: a Cloudflare token
with DNS edit rights on the zone, for the DNS-01 challenge. Seal it with
[`scripts/seal-secret.sh`](https://github.com/davydehaas98/homelab/blob/main/scripts/seal-secret.sh).

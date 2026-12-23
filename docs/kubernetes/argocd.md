# Argo CD

Source: [`kubernetes/core/argocd/`](https://github.com/davydehaas98/homelab/tree/main/kubernetes/core/argocd)

Keeps the cluster equal to `kubernetes/` on `main`, see [Apps](index.md). The UI is at <https://argocd.davydehaas.dev>,
with the Authentik login only; `authentik Admins` are admins.

Sealed with [`scripts/seal-secret.sh`](https://github.com/davydehaas98/homelab/blob/main/scripts/seal-secret.sh):

- `templates/homelab-repo-ssh-key.yaml`: Secret `homelab-repo-ssh-key`, label `argocd.argoproj.io/secret-type: repository`,
  keys `type` (`git`), `url` (`git@github.com:davydehaas98/homelab.git`) and `sshPrivateKey` (a deploy key of the repo).
- `templates/argocd-oidc-credentials.yaml`: Secret `argocd-oidc-credentials`, keys `client-id` and `client-secret`, see the
  [Authentik docs](authentik.md#oidc-clients).
- `templates/argocd-notifications-secret.yaml`: Secret `argocd-notifications-secret`, key `discord-webhook-url`, for the
  messages on failed syncs and unhealthy apps.

These only decrypt with the controller's key; restore it before rebuilding the cluster, see
[`docs/talos.md`](../talos.md#sealed-secrets-keys).

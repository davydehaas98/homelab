---
name: debug-app
description: >-
  Use when an app is OutOfSync, Degraded, Progressing for too long, fails to sync or start, or misbehaves. Read-only
  debugging that follows the way this cluster is wired, before anything is changed.
---

# Debug an app

Read-only first: `get`, `describe`, `logs`, `events`. Do not sync, delete, restart or edit anything until the cause is
known and the user agrees. The fix goes in git, as `AGENTS.md` says; a merge to `main` is a deployment.

The namespace is the app name unless `namespace:` is set in the app's `argocd.yaml`. Run the CLIs in the dev container.
Start with `scripts/debug-app.sh <app>`, which prints the Application, SealedSecrets, pods, warning events, previous
logs and route status, and changes nothing. The steps say what to make of it and where to dig further.

1. **Is it deployed at all?** The app needs `kubernetes/<group>/<app>/argocd.yaml` with `deploy: true`, and its
   group in the generator of `kubernetes/core/argocd/templates/applicationset.yaml`. Then
   `kubectl -n argocd get application <app> -o yaml` and read `status.conditions`, `status.sync`, `status.health` and
   `status.operationState.message`.
2. **Automated sync?** `autoSync: false` turns it off: OutOfSync is expected and only a manual sync moves it.
   **Health `Suspended`** is not a failure: a Deployment paused in the Argo CD UI (`spec.paused`, git never sets it,
   so it stays until `kubectl rollout resume`), a hibernated CloudNativePG cluster, or `suspend: true` in `argocd.yaml`.
   **No Application, but pods run**: `deploy: false` or a removed `argocd.yaml` deletes the Application and leaves its
   workloads, as the Applications have no finalizer (skill `remove-app`).
3. **Render fails** (`ComparisonError`, `InvalidSpecError`): reproduce with `helm dependency update` and
   `helm template kubernetes/<group>/<app> --api-versions monitoring.coreos.com/v1`. Typical causes are a values key
   that a chart bump renamed, a missing dependency, or a `null` in values that needs `valueFiles: [values.yaml]`.
4. **Sync fails on a missing CRD** (`no matches for kind`): the app depends on another app's CRDs
   (`sealed-secrets`, `envoy-gateway`, `prometheus-crd`). Failed first syncs are not retried. Check that the app
   owning the CRDs is Healthy, then ask the user to sync this one.
5. **Perpetually OutOfSync**: the API server adds defaults. Look at the resource's diff in the UI, or at
   `argocd app diff <app> --core`, which needs a kubeconfig whose context namespace is `argocd` and otherwise fails
   with `configmap "argocd-cm" not found`. Set it on a copy, as `~/.kube/config` is the host's:
   `cp ~/.kube/config /tmp/kubeconfig && export KUBECONFIG=/tmp/kubeconfig && kubectl config set-context --current
   --namespace=argocd`. Fix with `serverSideApply: true` (which adds `ServerSideDiff`) or `ignoreDifferences`, both
   in the app's `argocd.yaml`.
6. **SealedSecret not decrypting**: `kubectl -n <ns> get sealedsecret` and `describe` it, and
   `kubectl -n kube-system logs deploy/sealed-secrets-controller`. A seal is bound to its name and namespace, so a
   renamed Secret or a changed `namespace:` needs a re-seal (skill `seal-secret`). `no key could decrypt` means the
   controller lacks the key, see "Sealed-secrets keys" in `talos/README.md`.
7. **Healthy sync, broken pod**: `kubectl -n <ns> get pods`, then `describe pod` (events) and
   `logs --previous` for crash loops. Check, in order:
   - `ImagePullBackOff` or `exec format error`: the image has no build for the node (arm64 on the RK1s, amd64 on
     `midgard-0`).
   - `Pending` on a PVC: the StorageClass, the dataset of a static volume, or a pod without the toleration of
     `midgard-0`.
   - `ContainerCreating` with `verifyMount: volume is not ready`: the ZFSVolume lost `status.state`. Every pod that
     restarts then hangs, so check all of them (`kubernetes/storage/zfs-localpv/README.md`).
   - `FailedMount` on a Secret or ConfigMap: it is missing or in another namespace.
8. **Reachable?** `kubectl -n <ns> get httproute` and check it is `Accepted` and `ResolvedRefs`, with parent Gateway
   `envoy-gateway`, `sectionName: web-https`. Then the DNS record in
   `terraform/cloudflare/davydehaas.dev/dns_record.tf`.
   A `SecurityPolicy` whose Secret is missing breaks the route, and one left `Invalid` by an Authentik restart makes it
   answer 500 (skill `add-oidc-client`).

Deleting an Application (also by a rename or a move) runs the chart's pre-delete and post-delete hooks, which Argo CD
marks with `pre-delete-finalizer`/`post-delete-finalizer` on the Application: Kyverno's scale it to 0 and remove its
webhooks, until the new Application syncs it back.

Report the cause with the evidence (the message or event that shows it), the file that has to change, and what you did
not check. Do not claim a cause that you only inferred.

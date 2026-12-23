# tuppr

Source: [`kubernetes/core/tuppr/`](https://github.com/davydehaas98/homelab/tree/main/kubernetes/core/tuppr)

Upgrades Talos and Kubernetes to the versions in `values.yaml`, one node at a time, with each node keeping its own
schematic. Renovate bumps the versions; keep them equal to `talosctl` and `kubectl` in `mise.toml`.

The app is synced by hand, and **a sync starts the upgrade**. Before it:

- All nodes are `Ready` and etcd has all its members.
- The diff holds only the versions you mean to install: Talos and Kubernetes are pending separately, and one sync
  applies both.
- The Talos version supports the Kubernetes version, and [Cilium](cilium.md) does too.

A node whose config names another installer image than it runs is refused; upgrade it by hand, see
[Talos](../talos.md#upgrades).

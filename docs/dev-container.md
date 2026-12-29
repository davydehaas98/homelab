# Dev container

Debian with the CLIs from [`mise.toml`](https://github.com/davydehaas98/homelab/blob/main/mise.toml) and Claude Code, on Windows or macOS.
It mounts `~/.claude/CLAUDE.md`, `~/.gitconfig`, `~/.kube`, `~/.oci`, `~/.ssh` and `~/.talos` from the host, all read-only except `~/.kube` and `~/.talos`.
Versions Renovate bumps install on first use, without a rebuild.
The `devcontainer` workflow builds the image on every pull request that changes it.

## Podman

In VS Code set `dev.containers.dockerPath` to `podman` and `dev.containers.mountWaylandSocket` to `false`, and don't
let it install Docker in WSL. On Windows, name the Podman connection (not its URI, whose port changes when the
machine is recreated) and restart VS Code:

```powershell
[Environment]::SetEnvironmentVariable('CONTAINER_CONNECTION', 'podman-machine-default', 'User')
```

When `podman` says the connection is refused, run `pwsh .devcontainer/podman-fix.ps1`: it restarts the machine, whose SSH
port can stop listening while it shows as running.

## Desktop app

The container runs sshd on `127.0.0.1:2222` for the Code tab's SSH sessions, and stays up when VS Code closes.
It lets in `~/.ssh/id_ed25519`, which Git in the container also signs and pushes with, so it must have no passphrase.

Add the host to `~/.ssh/config`: `HostName 127.0.0.1`, `Port 2222`, `User root`, the key as `IdentityFile` and
`IdentityAgent none`.
Then add its alias as an SSH connection in the desktop app, with folder `/workspaces/homelab`.

The container also serves Remote Control as `homelab`, for the Claude app, once `claude` in `/workspaces/homelab` has
trusted the folder and `claude remote-control` has been enabled there by hand; its log is `/var/log/remote-control.log`.

## Cluster CLIs

`kubectl`, `helm` and `kubeseal` use `~/.kube/config` as it is. `argocd --core` talks to the cluster through the
kubeconfig and looks for its config in the context's namespace, so it fails with `configmap "argocd-cm" not found`
until that is `argocd`. `~/.kube/config` is a bind mount of the host's, so to leave it alone, set the namespace on a
copy:

```shell
cp ~/.kube/config /tmp/kubeconfig && export KUBECONFIG=/tmp/kubeconfig
kubectl config set-context --current --namespace=argocd
argocd app list --core
```

`talosctl` uses `~/.talos/config`.

`gh` keeps its login in the `homelab-gh-config` volume; log in once with `gh auth login`.

## Claude Code

Run `claude`; its login, sessions and memory are kept in the `homelab-claude` volume. `.mcp.json` adds the read-only Grafana MCP
server in the cluster (`kubernetes/monitoring/grafana-mcp`), which needs the `server-token` of its sealed
`grafana-mcp-credentials`. Set it on the host and restart VS Code:

```powershell
[Environment]::SetEnvironmentVariable('GRAFANA_MCP_TOKEN', '<token>', 'User')
```

## Git

Git in the container signs commits and authenticates to GitHub with a copy of `~/.ssh/id_ed25519`, without an SSH agent.
Its name, email and signing settings come from the host's `~/.gitconfig`.
Check with `ssh -T git@github.com`.

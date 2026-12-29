#!/bin/sh
set -e
#
# Starts sshd for the desktop app's SSH sessions, with a host key that outlives the container and the container's
# environment, which SSH sessions don't get otherwise, and Remote Control for the Claude app.

mkdir -p /run/sshd
KEY=/root/.claude/ssh_host_ed25519_key
[ -f "${KEY}" ] || ssh-keygen -q -t ed25519 -N "" -f "${KEY}"

{
    printf 'SetEnv'
    for VAR in CLAUDE_CONFIG_DIR EDITOR GIT_CONFIG_COUNT GIT_CONFIG_KEY_0 GIT_CONFIG_KEY_1 GIT_CONFIG_VALUE_0 GIT_CONFIG_VALUE_1 \
        GRAFANA_MCP_TOKEN MISE_DATA_DIR MISE_TRUSTED_CONFIG_PATHS PATH; do
        printf ' "%s=%s"' "${VAR}" "$(printenv "${VAR}")"
    done
    echo
} > /etc/ssh/sshd_config.d/env.conf
chmod 600 /etc/ssh/sshd_config.d/env.conf

# Copies, as SSH refuses the file mode of a Windows mount; a missing file must not stop the container
install -D -m 600 -t /root/.ssh /run/host/ssh/id_ed25519 /run/host/ssh/known_hosts || true

# Remote Control for the phone; it only starts once an interactive `claude` in /workspaces/homelab has trusted the
# folder and enabled Remote Control, and gives up after a long network outage, hence the loop
(
    cd /workspaces/homelab
    while true; do
        claude remote-control --name homelab < /dev/null >> /var/log/remote-control.log 2>&1 || true
        sleep 60
    done
) &

exec /usr/sbin/sshd -D -e

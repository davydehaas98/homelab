FROM debian:13.8-slim@sha256:faa19aad47c2bab02ff384beff2e98af8a452d6a089015a639b502e123d48979

RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl git jq less nano openssh-client openssh-server tzdata xz-utils \
    && rm -rf /var/lib/apt/lists/* \
    && ln -sf /usr/share/zoneinfo/Europe/Amsterdam /etc/localtime

# Trusting the workspace's mise.toml installs bumped versions on first use
COPY --from=jdxcode/mise:2026.12.23 /usr/local/bin/mise /usr/local/bin/mise
ENV MISE_DATA_DIR=/opt/mise \
    MISE_TRUSTED_CONFIG_PATHS=/workspaces \
    PATH="/opt/mise/shims:${PATH}"
COPY mise.toml /etc/mise/config.toml
# CI passes a token, as GitHub limits downloads without one; elsewhere it is empty
RUN --mount=type=secret,id=github_token GITHUB_TOKEN="$(cat /run/secrets/github_token 2>/dev/null)" mise install

ENV CLAUDE_CONFIG_DIR=/root/.claude \
    EDITOR=nano

# Over the host's ~/.gitconfig, whose key and signing program are for the host
ENV GIT_CONFIG_COUNT=2 \
    GIT_CONFIG_KEY_0=user.signingkey GIT_CONFIG_VALUE_0=/root/.ssh/id_ed25519 \
    GIT_CONFIG_KEY_1=gpg.ssh.program GIT_CONFIG_VALUE_1=ssh-keygen

# For the desktop app's SSH sessions
RUN git config --system --add safe.directory /workspaces/homelab \
    && git config --system include.path /run/host/gitconfig \
    && echo 'export PATH="/opt/mise/shims:${PATH}"' > /etc/profile.d/mise.sh
COPY .devcontainer/sshd.conf /etc/ssh/sshd_config.d/homelab.conf
COPY .devcontainer/sshd.sh /usr/local/bin/sshd.sh
CMD ["sh", "/usr/local/bin/sshd.sh"]

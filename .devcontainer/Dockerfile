FROM debian:13.8-slim@sha256:faa19aad47c2bab02ff384beff2e98af8a452d6a089015a639b502e123d48979

RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl git jq openssh-client xz-utils && rm -rf /var/lib/apt/lists/*

# Trusting the workspace's mise.toml installs bumped versions on first use
COPY --from=jdxcode/mise:2026.12.20 /usr/local/bin/mise /usr/local/bin/mise
ENV MISE_DATA_DIR=/opt/mise \
    MISE_TRUSTED_CONFIG_PATHS=/workspaces \
    PATH="/opt/mise/shims:${PATH}"
COPY mise.toml /etc/mise/config.toml
RUN mise install

ENV CLAUDE_CONFIG_DIR=/root/.claude

# Over the host's ~/.gitconfig, whose key and signing program are for the host
ENV GIT_CONFIG_COUNT=2 \
    GIT_CONFIG_KEY_0=user.signingkey GIT_CONFIG_VALUE_0=/root/.ssh/id_ed25519 \
    GIT_CONFIG_KEY_1=gpg.ssh.program GIT_CONFIG_VALUE_1=ssh-keygen

# For the desktop app's SSH sessions
RUN apt-get update && apt-get install -y --no-install-recommends openssh-server && rm -rf /var/lib/apt/lists/* \
    && git config --system --add safe.directory /workspaces/homelab \
    && git config --system include.path /run/host/gitconfig \
    && echo 'export PATH="/opt/mise/shims:${PATH}"' > /etc/profile.d/mise.sh
COPY .devcontainer/sshd.conf /etc/ssh/sshd_config.d/homelab.conf
COPY .devcontainer/sshd.sh /usr/local/bin/sshd.sh
CMD ["sh", "/usr/local/bin/sshd.sh"]

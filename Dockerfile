# code-server — Railway wrapper
#
# Upstream: coder/code-server (MIT), 80k+ GitHub stars. code-server is
# VS Code running on a remote server, accessed in the browser: editor,
# integrated terminal, extensions (Open VSX), and git, from any device.
#
# Pin: digest of upstream's official `codercom/code-server:4.151.0`
# image (released 2026-12-17). Digest-only FROM (no tag): Railpack
# fails to detect a Dockerfile whose FROM carries both a tag and a
# digest, so the digest-only form is required for redeploys to keep
# building (proven 2026-11-05, TimeTagger).
#
# Why this wrapper exists:
# - The marketplace leader template asks for a required GIT_REPO and
#   PASSWORD, ships no volume (workspace and extensions vanish on
#   redeploy), and sets no healthcheck. This template asks for exactly
#   one field — PASSWORD, the password you sign in with — mounts a
#   persistent volume at /home/coder, and healthchecks /healthz
#   (unauthenticated, upstream-documented).
# - The stock image has no Node.js or Python. Both are installed at
#   BUILD time (Node 22.24.0 official tarball, Debian Python 3), along
#   with the Claude Code and Codex CLIs (pinned npm versions), so a
#   fresh deploy opens ready for AI-assisted coding instead of
#   downloading toolchains on first boot. Sign in to either agent from
#   the integrated terminal, or add ANTHROPIC_API_KEY / OPENAI_API_KEY
#   variables after deploy (see README).
# - code-server does not read Railway's injected $PORT, so the
#   entrypoint binds 0.0.0.0:${PORT:-8080} explicitly. Never hardcode
#   a port Railway did not assign.
# - Railway mounts persistent volumes root-owned. The entrypoint runs
#   as root only to hand /home/coder to the `coder` user (uid 1000),
#   seed a welcome workspace on first boot, and run any executable
#   scripts in ~/entrypoint.d; code-server itself runs as `coder`,
#   never root, so the terminal and extensions get a normal user.
# - Telemetry and the update check are disabled; workspace trust is
#   disabled because the workspace is the deployer's own volume.
#
# Memory: code-server idles at a few hundred MB; extensions and agent
# sessions add more. Hobby plan or above; 1 GB+ recommended.

# codercom/code-server:4.151.0 (2026-12-17)
FROM codercom/code-server@sha256:b38b1610d4571f3d63ef45ee6382ec5737fc333224f3e2e5a10e53bcead028ea

LABEL org.opencontainers.image.source="https://github.com/INAPP-Mobile/code-server"

USER root

# Python 3 + build tools + ripgrep/jq for the terminal and agents.
RUN apt-get update \
  && apt-get install -y --no-install-recommends \
    build-essential \
    jq \
    python3 \
    python3-pip \
    python3-venv \
    ripgrep \
    unzip \
    xz-utils \
  && rm -rf /var/lib/apt/lists/*

# Node.js 22.24.0 (official tarball) into /usr/local, then the two
# agent CLIs at pinned versions. /usr/local is outside the volume, so
# the toolchain survives the /home/coder mount.
ARG NODE_VERSION=22.24.0
ARG CLAUDE_CODE_VERSION=2.1.353
ARG CODEX_VERSION=0.179.0
RUN ARCH="$(dpkg --print-architecture)" \
  && case "$ARCH" in amd64) NODE_ARCH=x64 ;; arm64) NODE_ARCH=arm64 ;; *) echo "unsupported arch $ARCH" >&2; exit 1 ;; esac \
  && curl -fsSL "https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-${NODE_ARCH}.tar.xz" -o /tmp/node.tar.xz \
  && tar -xJf /tmp/node.tar.xz -C /usr/local --strip-components=1 \
  && rm /tmp/node.tar.xz \
  && node --version \
  && npm install -g --no-fund --no-audit \
    "@anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}" \
    "@openai/codex@${CODEX_VERSION}" \
  && npm cache clean --force \
  && claude --version \
  && codex --version

ENV HOME=/home/coder \
    USER=coder \
    ENTRYPOINTD=/home/coder/entrypoint.d

COPY entrypoint.sh /railway-entrypoint.sh
RUN chmod +x /railway-entrypoint.sh

EXPOSE 8080

ENTRYPOINT ["/railway-entrypoint.sh"]

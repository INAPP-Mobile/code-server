#!/bin/sh
# Railway entrypoint for code-server.
#
# Runs as root only to prepare the root-owned volume at /home/coder,
# then drops to the `coder` user (uid 1000) for code-server itself.
set -eu

HOME_DIR=/home/coder
WORKSPACE="$HOME_DIR/workspace"

mkdir -p "$WORKSPACE" "$HOME_DIR/.config/code-server" "$HOME_DIR/entrypoint.d"

# Seed a welcome workspace on first boot only.
if [ ! -e "$WORKSPACE/README.md" ] && [ -z "$(ls -A "$WORKSPACE" 2>/dev/null)" ]; then
  cat > "$WORKSPACE/README.md" <<'EOF'
# Welcome to your code-server

This is VS Code in your browser, running on Railway. Everything in
`/home/coder` — this workspace, your settings, and your extensions —
lives on a persistent volume and survives redeploys.

## Preinstalled

- Node.js 22 (`node`, `npm`), Python 3 (`python3`, `pip`)
- git, ripgrep (`rg`), jq, build tools
- Claude Code (`claude`) and Codex (`codex`) CLIs

## Using the AI agents

Open the integrated terminal (Terminal → New Terminal) and run
`claude` or `codex`. Each signs in with your own subscription or API
key — the sign-in link opens in your browser, and you paste the code
back into the terminal. Alternatively, add `ANTHROPIC_API_KEY` or
`OPENAI_API_KEY` in this service's Variables tab on Railway and
redeploy.

## Notes

- Clone your repos into `~/workspace`, or drag files into the explorer.
- Install extensions from the Extensions view (Open VSX registry).
- Scripts placed in `~/entrypoint.d` (executable) run at every start,
  as the `coder` user — use them for extra toolchains or dotfiles.
- Your sign-in password is the `PASSWORD` variable. Change it in the
  Variables tab and redeploy. Use a strong one: anyone with it gets a
  terminal on this service.
EOF
fi

# Hand the volume to coder. Only recurse when ownership is wrong, so
# restarts with a large workspace stay fast.
if [ "$(stat -c %u "$HOME_DIR")" != "1000" ]; then
  chown -R coder:coder "$HOME_DIR"
else
  chown coder:coder "$WORKSPACE" "$HOME_DIR/.config" "$HOME_DIR/.config/code-server" "$HOME_DIR/entrypoint.d" 2>/dev/null || true
  [ -e "$WORKSPACE/README.md" ] && chown coder:coder "$WORKSPACE/README.md" || true
fi

# User startup scripts (upstream entrypoint.d convention), as coder.
if [ -d "$HOME_DIR/entrypoint.d" ]; then
  for script in "$HOME_DIR/entrypoint.d"/*; do
    if [ -f "$script" ] && [ -x "$script" ]; then
      echo "entrypoint.d: running $script"
      setpriv --reuid=coder --regid=coder --init-groups \
        env HOME="$HOME_DIR" USER=coder LOGNAME=coder "$script" || \
        echo "entrypoint.d: $script failed (continuing)"
    fi
  done
fi

if [ -z "${PASSWORD:-}" ] && [ -z "${HASHED_PASSWORD:-}" ]; then
  echo "WARNING: PASSWORD is not set; code-server will generate one in ~/.config/code-server/config.yaml on the volume."
fi

echo "starting code-server on 0.0.0.0:${PORT:-8080} (workspace $WORKSPACE)"
exec setpriv --reuid=coder --regid=coder --init-groups \
  env HOME="$HOME_DIR" USER=coder LOGNAME=coder \
  dumb-init /usr/bin/code-server \
    --bind-addr "0.0.0.0:${PORT:-8080}" \
    --auth password \
    --disable-telemetry \
    --disable-update-check \
    --disable-workspace-trust \
    --welcome-text "Welcome to code-server on Railway" \
    "$WORKSPACE"

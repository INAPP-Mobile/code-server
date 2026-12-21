# code-server

VS Code in your browser, running on Railway — editor, integrated
terminal, extensions, and git, from any device. This template
preinstalls Node.js 22, Python 3, and the Claude Code and Codex CLIs
at build time, mounts a persistent volume over your whole home
directory, and asks for exactly one thing at deploy: the password you
will sign in with.

[![Deploy on Railway](https://railway.app/button.svg)](https://railway.com/deploy/code-server-6?utm_campaign=code-server)

![code-server in the browser](assets/screenshot.png)

*Screenshot: upstream code-server project (coder/code-server), MIT.*

## Deploy and Host

Click Deploy, choose a strong `PASSWORD`, and wait for the build —
the image installs Node, Python, Claude Code, and Codex, so the first
build takes a few minutes. Then open the service's public domain and
sign in with your password. Your workspace opens at
`~/workspace` with a welcome README.

What gets deployed:

- **code-server 4.151.0** (official upstream image, pinned by digest)
- **Node.js 22.24.0 + Python 3** and build tools in the terminal
- **Claude Code and Codex CLIs** preinstalled, ready to sign in
- **Persistent volume at `/home/coder`** — workspace, settings, and
  extensions survive redeploys

## Why Deploy

- **One field, no surprises.** No required git-repo field, no
  generated password to hunt down in a dashboard. The password you
  type at deploy is the password you sign in with.
- **Persistence by default.** Many code-server templates lose your
  workspace and extensions on every redeploy. Here the whole home
  directory is on a volume.
- **Agents ready on first boot.** Claude Code and Codex are installed
  in the image, not downloaded by a first-boot script that can fail
  or stall the healthcheck.
- **Runs as a normal user.** The entrypoint prepares the volume as
  root, then drops to the `coder` user. Telemetry and update checks
  are off; `/healthz` is the healthcheck.

## Common Use Cases

- A cloud dev environment you can open from a tablet, a work laptop,
  or a borrowed machine
- Running Claude Code or Codex sessions against a repo that lives on
  the volume, without keeping your own machine awake
- A persistent scratch space for scripts, notebooks, and prototypes
  with Node and Python already installed
- Reviewing or hot-fixing a project from anywhere with a browser

## Using the AI agents

Open the integrated terminal and run `claude` or `codex`. Each signs
in with your own subscription or API key: the sign-in link opens in
your browser and you paste the code back into the terminal.
Alternatively, add `ANTHROPIC_API_KEY` or `OPENAI_API_KEY` in the
service's Variables tab and redeploy. Agent config and history live
in your home directory on the volume, so sign-ins persist.

## Configuration

The deploy form has one field. Everything else is baked in or
optional after deploy.

| Variable | Value | Notes |
| --- | --- | --- |
| `PASSWORD` | you choose at deploy | Sign-in password. Use a strong one — anyone with it gets a terminal on this service. Change it in the Variables tab and redeploy. |
| `HASHED_PASSWORD` | optional, after deploy | Argon2-hashed alternative to `PASSWORD` (`echo -n "pw" \| npx argon2-cli -e`). If set, it takes precedence. |
| `ANTHROPIC_API_KEY` | optional, after deploy | API-key auth for Claude Code. Leave unset to sign in with a subscription in the terminal. |
| `OPENAI_API_KEY` | optional, after deploy | API-key auth for Codex. Leave unset to sign in with a ChatGPT account in the terminal. |
| `ENTRYPOINTD` | `/home/coder/entrypoint.d` | Executable scripts in this folder run at every start, as the `coder` user — extra toolchains, dotfiles, repo clones. |
| `PORT` | injected by Railway | code-server binds `0.0.0.0:$PORT` via the entrypoint. Never hardcode it. |

Baked into the image: telemetry and update check disabled, workspace
trust disabled (the workspace is your own volume), extensions from
the Open VSX registry.

### Deployment Dependencies

| Setting | Value |
| --- | --- |
| Runtime | code-server 4.151.0 on Debian 13, Node.js 22.24.0, Python 3 |
| Plan | Hobby or above; 1 GB+ RAM recommended for extensions and agent sessions |
| Port | Railway-injected `$PORT`, bound explicitly by the entrypoint |
| Persistence | Volume at `/home/coder` (workspace, settings, extensions, agent config) |
| Healthcheck | `/healthz` (unauthenticated) |

Upstream: [coder/code-server](https://github.com/coder/code-server)
(MIT). This template is a Railway wrapper around the official image;
code-server is not affiliated with this template.

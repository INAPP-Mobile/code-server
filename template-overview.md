# Deploy and Host code-server on Railway

[![Deploy on Railway](https://railway.app/button.svg)](https://railway.com/deploy/code-server-6?utm_campaign=code-server)

![code-server in the browser](https://raw.githubusercontent.com/INAPP-Mobile/code-server/main/assets/screenshot.png)

code-server is VS Code running on a server, accessed in your
browser: editor, integrated terminal, extensions, and git, from any
device. This template preinstalls Node.js, Python, and the Claude
Code and Codex CLIs, keeps your whole home directory on a persistent
volume, and asks for one thing at deploy — the password you sign in
with. Choose a strong one: anyone with it gets a terminal.

What gets deployed:

- **code-server 4.151.0** — official upstream image, pinned by digest
- **Node.js 22 + Python 3** with build tools, ready in the terminal
- **Claude Code and Codex CLIs** preinstalled at build time
- **Persistent volume at `/home/coder`** — workspace, settings, and
  extensions survive redeploys

## About Hosting

One service, no companions. The entrypoint runs as root only to hand
the root-owned volume to the `coder` user and seed a welcome
workspace, then code-server runs as that normal user, bound to
Railway's injected port. Telemetry and the update check are off, and
Railway healthchecks the unauthenticated `/healthz` endpoint.

The first build takes a few minutes because Node, Python, and the
agent CLIs are installed into the image — that is deliberate, so a
fresh deploy opens ready to work instead of downloading toolchains
on first boot while the healthcheck waits.

## Why Deploy

- **One field.** No required git-repo field and no generated password
  to hunt down — the password you type at deploy is your sign-in.
- **Persistence by default.** Workspace, extensions, settings, and
  agent sign-ins live on the volume and survive redeploys.
- **Agents ready immediately.** Run `claude` or `codex` in the
  integrated terminal and sign in with your own subscription or API
  key.
- **Pinned and healthchecked.** Exact upstream version by digest,
  `/healthz` healthcheck, normal non-root user.

## Common Use Cases

- A cloud dev environment openable from a tablet or borrowed laptop
- Claude Code / Codex sessions against a repo on the volume, without
  keeping your own machine awake
- A persistent Node + Python scratch space for scripts and prototypes
- Reviewing or hot-fixing a project from anywhere with a browser

## Dependencies for code-server Hosting

code-server needs only this service and its volume. Extensions come
from the Open VSX registry. Claude Code and Codex each need your own
subscription sign-in or API key — neither is included, and no key is
asked for on the deploy form.

| Variable | Value | Notes |
| --- | --- | --- |
| `PASSWORD` | you choose at deploy | The only deploy-form field. Strong password — it guards a terminal. Change it in the Variables tab and redeploy. |
| `ANTHROPIC_API_KEY` / `OPENAI_API_KEY` | optional, after deploy | API-key auth for the agents. Leave unset to sign in interactively in the terminal. |
| `HASHED_PASSWORD` | optional, after deploy | Argon2-hashed alternative to `PASSWORD`. |
| `ENTRYPOINTD` | `/home/coder/entrypoint.d` | Executable scripts there run at every start, as `coder`. |
| `PORT` | injected by Railway | Bound explicitly by the entrypoint; never hardcode it. |

Baked in: telemetry and update check disabled, workspace trust
disabled for your own volume, welcome workspace seeded on first boot.

### Deployment Dependencies

| Setting | Value |
| --- | --- |
| Runtime | code-server 4.151.0 (Debian 13), Node.js 22.24.0, Python 3 |
| Plan | Hobby or above; 1 GB+ RAM recommended for extensions and agent sessions |
| Port | Railway-injected `$PORT` |
| Persistence | Volume at `/home/coder` |
| Healthcheck | `/healthz` |

Upstream: [coder/code-server](https://github.com/coder/code-server)
(MIT). Screenshot from the upstream project. This is a community
Railway wrapper, not affiliated with Coder.

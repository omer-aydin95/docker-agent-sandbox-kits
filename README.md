# Docker Agent Sandbox Kit

An agent-neutral collection of Docker Sandbox v3 mixins for creating fresh, reproducible development sandboxes.

The project deliberately uses Docker's maintained `sbx/shell` workload as its base. It does not install or configure an AI agent. Add only the toolchain mixins you need, then install and test agents manually inside each sandbox.

## Design

- **One workload:** `docker.io/sbx/shell:1.1.0` provides the agentless shell environment.
- **Composable mixins:** each directory under `mixins/` adds one toolchain or capability.
- **Least-privilege networking:** a mixin requests only the runtime destinations needed by the tool it adds.
- **Fresh environments:** use a new sandbox name for each combination you want to test.
- **Adding a new mixin:** check [docs/ADDING-MIXINS.md](docs/ADDING-MIXINS.md) for more information.

## What the base shell already includes

The official shell workload currently provides Bash, Git, apt, Docker Engine with Compose and Buildx, curl, GitHub CLI (`gh`), jq, Make, Python 3, pip, and uv. It runs as the non-root `agent` user with passwordless sudo.

This repository does not reinstall those packages.

## Requirements

- Docker Desktop with Docker Sandboxes enabled.
- `sbx` CLI v0.45.0 or newer
- Docker Buildx available through Docker Desktop.

## Example with node js on Windows

From the repository root:

```powershell
sbx run docker.io/sbx/shell:1.1.0 `
  --name node-lab `
  --kit .\mixins\nodejs `
  .
```

The first run builds the local mixin and combines it with the shell workload. The sandbox opens an interactive Bash session.

Inside the sandbox, verify the tools:

```bash
node --version
npm --version
python3 --version
uv --version
git --version
```

The Node.js mixin defaults to Node.js 26. To try a different supported major:

```powershell
sbx run docker.io/sbx/shell:1.1.0 `
  --name node24-lab `
  --kit .\mixins\nodejs `
  --kit-arg nodeMajor=24 `
  .
```

Supported majors are listed in `mixins/nodejs/nodejs.yaml`. Change that list deliberately if you want to add or remove supported branches.

## Inspect a mixin before creating a sandbox

```powershell
sbx kit inspect .\mixins\nodejs --format yaml
```

The descriptor declares the build-time Node.js major argument and a runtime network request for `registry.npmjs.org:443`.

## Networking

A mixin should declare the runtime network destinations its tool needs. See [docs/NETWORKING.md](docs/NETWORKING.md) for the separation between build-time downloads, runtime sandbox access, and host/organization policy.

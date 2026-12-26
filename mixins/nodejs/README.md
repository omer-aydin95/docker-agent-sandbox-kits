# Node.js mixin

Adds the official Node.js runtime and npm to Docker's agentless `sbx/shell` workload.

## Contents

- Node.js: configurable major line (22, 24, or 26); defaults to 26.
- npm: included in the official Node.js image.
- Runtime network request: `registry.npmjs.org:443` for `npm install`, `npm ci`, `npx`, and similar registry operations.

It does not install an AI agent, pnpm, Yarn, Bun, Playwright, or project dependencies. Those can be separate mixins.

## Use

```powershell
sbx run docker.io/sbx/shell:1.1.0 `
  --name node-lab `
  --kit .\mixins\nodejs `
  .
```

Override the major version:

```powershell
sbx run docker.io/sbx/shell:1.1.0 `
  --name node24-lab `
  --kit .\mixins\nodejs `
  --kit-arg nodeMajor=24 `
  .
```

## Implementation

The descriptor maps `nodeMajor` to Dockerfile build argument `NODE_MAJOR`. The Dockerfile uses the matching official `node:<major>-trixie-slim` image as a build stage, then copies `/usr/local` into a `scratch` final stage. The mixin therefore adds the Node installation without replacing the shell workload's startup configuration. It also copies libatomic into the mixin layer by discovering the architecture-specific location dynamically.

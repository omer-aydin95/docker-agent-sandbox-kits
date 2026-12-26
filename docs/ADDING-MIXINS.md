# Adding mixins

## Recommended conventions

1. **One mixin, one responsibility.** Keep Node.js, Go, browser automation, database clients, and individual agents separate.
2. **Do not duplicate the shell workload.** It already supplies Bash, Git, curl, `gh`, jq, Make, Python 3, pip, uv, apt, and Docker tooling.
3. **Pin or expose versions.** Use a descriptor `args` entry for a version that users should be able to select. Map it to a Dockerfile `ARG` with `buildArg` when it affects the image build.
4. **Keep mixin overlays small.** Prefer a multi-stage build ending in `FROM scratch` and copy only the required executable/files. Check shared-library requirements against the shell workload.
5. **Declare only necessary runtime network access.** Keep rules close to the mixin that needs them. Do not add broad wildcard domains as a convenience.
6. **Keep secrets out of images and arguments.** Use Docker Sandbox credential capabilities and host-side secrets for credentials.
7. **Use capabilities for sandbox behavior.** Dockerfile instructions install files at build time; network, credential, lifecycle, and other capabilities are declared in the YAML descriptor.
8. **Runtime dependencies.** Every mixin must include all runtime dependencies that aren't guaranteed to exist in the base workload.

## Minimal mixin template

```yaml
# syntax=docker/sandbox-kit:3
schemaVersion: "3"
kind: mixin
displayName: Example tool

args:
  version:
    default: "1.0.0"
    description: "Tool version to install."
    pattern: '^[0-9]+\.[0-9]+\.[0-9]+$'
    buildArg: TOOL_VERSION

capabilities:
  - type: com.docker.sandbox/network-policy@1
    config:
      runtime:
        allow:
          - example.invalid:443
```

Pair it with `<mixin-name>.dockerfile`. Replace the example argument, build, and network destination with the tool's actual installation requirements.

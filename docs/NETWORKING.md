# Networking model

Docker Sandbox networking has several distinct layers. Keep them separate when debugging.

## 1. Image-build downloads

A Dockerfile's `FROM`, `RUN curl`, and package installation steps execute during image build. These downloads use the build environment's network; they are not runtime sandbox requests.

## 2. Runtime access requested by a mixin

Example Node.js descriptor requests:

```yaml
capabilities:
  - type: com.docker.sandbox/network-policy@1
    config:
      runtime:
        allow:
          - registry.npmjs.org:443
```

That is the access npm needs for the default public registry. Add other hosts only when a specific tool or workflow requires them.

## 3. Host, organization, and sandbox policy

A kit's allow rule is a request, not a way to override a stricter host or organization policy. Effective access is constrained by the policy in force for the sandbox. If a request fails, inspect the sandbox policy/logs and identify the exact blocked hostname before widening access.

## 4. apt in the base shell

The official shell workload has `apt`, but its own documentation notes that apt sources such as `deb.debian.org` and `dhi.io` must be reachable under the active policy. The Node.js mixin does not run apt inside the sandbox, so it does not add those domains. Add them only to the relevant development profile or sandbox policy when you intentionally install apt packages at runtime.

## 5. Credentials

Network access and credentials are separate capabilities. Do not put API keys in Dockerfiles, build arguments, descriptors, or source control. Use Docker Sandbox's credential capability and host-side secret store for agent/API credentials.

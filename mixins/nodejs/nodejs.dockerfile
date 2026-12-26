# The shell workload is Debian-based. Use the matching Debian trixie variant
# of the official Node image so the Node runtime's shared-library requirements
# are compatible with the workload.
ARG NODE_MAJOR=26
FROM node:${NODE_MAJOR}-trixie-slim AS node-runtime

# Copy libatomic into the mixin layer.
# Discover the architecture-specific location dynamically.
RUN set -eux; \
    libatomic="$(find /usr/lib -type f -name 'libatomic.so.1.*' -print -quit)"; \
    test -n "$libatomic"; \
    mkdir -p /out/usr/lib; \
    cp "$libatomic" /out/usr/lib/libatomic.so.1

# A mixin is an overlay: copy only the toolchain files into an empty image.
# The shell workload retains its own entrypoint, user, working directory,
# and base filesystem.
FROM scratch
COPY --from=node-runtime /usr/local/ /usr/local/
COPY --from=node-runtime /out/ /

# Use the official Go image only as a build source. The final mixin layer
# contains the Go toolchain and small launch wrappers, not the build image.
ARG GO_VERSION=1.27.5
FROM golang:${GO_VERSION}-trixie AS go-runtime

COPY go-wrapper /tmp/go-wrapper
COPY gofmt-wrapper /tmp/gofmt-wrapper
COPY go.sh /tmp/go.sh

RUN set -eux; \
    chmod 0755 /tmp/go-wrapper /tmp/gofmt-wrapper; \
    mkdir -p /out/usr/local/bin /out/etc/profile.d; \
    cp /tmp/go-wrapper /out/usr/local/bin/go; \
    cp /tmp/gofmt-wrapper /out/usr/local/bin/gofmt; \
    cp /tmp/go.sh /out/etc/profile.d/go.sh

# Mixins are filesystem overlays. Keep the shell workload's user, entrypoint,
# environment and base OS; add only Go and its wrappers.
FROM scratch
COPY --from=go-runtime /usr/local/go/ /usr/local/go/
COPY --from=go-runtime /out/ /

# Go toolchain mixin

Adds the official Go toolchain to Docker's agentless `sbx/shell` workload.

## Contents

- Go: defaults to the exact release `1.27.5`; select another exact patch with `goVersion`.
- `go` and `gofmt` wrappers that set `GOROOT` and expose `$GOPATH/bin` for Go-installed tools.
- `/etc/profile.d/go.sh` for interactive login shells.
- Runtime access to the public Go module proxy, checksum database, and Google Cloud Storage (used by module downloads).

It does not install GCC or other C toolchains. Pure-Go builds work without them. Projects that need cgo must add a separate compiler/build-tools mixin or install the required compiler in the sandbox.

## Use

```powershell
sbx run docker.io/sbx/shell:1.1.0 `
  --name go-lab `
  --kit .\mixins\go `
  .
```

Choose another exact release:

```powershell
sbx run docker.io/sbx/shell:1.1.0 `
  --name go126-lab `
  --kit .\mixins\go `
  --kit-arg goVersion=1.26.12 `
  .
```

## Verify

```bash
go version
gofmt -h
go env GOROOT GOPATH
```

A basic compile/run smoke test:

```bash
mkdir -p /tmp/go-smoke && cd /tmp/go-smoke
go mod init example.com/smoke
cat > main.go <<'EOF2'
package main

import "fmt"

func main() { fmt.Println("Go toolchain ready") }
EOF2
go run .
```

## Network notes

The mixin allows `proxy.golang.org`, `sum.golang.org`, and `storage.googleapis.com` over HTTPS. Projects that fetch modules directly from source control may also need the relevant VCS host, such as GitHub or GitLab, allowed by the sandbox's effective network policy. Add only the hosts your dependencies actually use.

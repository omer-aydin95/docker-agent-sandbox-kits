# Go environment for login shells.
export GOROOT=/usr/local/go
export GOPATH="${GOPATH:-${HOME:-/home/agent}/go}"
export PATH="$GOROOT/bin:$GOPATH/bin:$PATH"

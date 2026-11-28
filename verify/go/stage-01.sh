# Stage 1 — Isolated dev environment

section "Dev container"
check_file .devcontainer/devcontainer.json "create it — see task 1.2"
check_grep .devcontainer/devcontainer.json '"(image|build|dockerFile|dockerComposeFile)"' \
    "devcontainer.json says which image (or Dockerfile) to use" 'e.g. "image": "mcr.microsoft.com/devcontainers/go:1-bookworm"'

section "Pinned toolchain"
check_file go.mod "go mod init github.com/YOUR-USER/slug (task 1.3)"
go_line="$(gomod_directive go)"
toolchain="$(gomod_directive toolchain)"
if [[ -n "$go_line" ]]; then pass "go.mod declares the minimum Go version (go $go_line)"
else fail "go.mod has no go line" "go mod edit -go=1.26.0"; fi
if [[ -n "$toolchain" ]]; then pass "go.mod pins a toolchain ($toolchain)"
else fail "go.mod has no toolchain line" "go mod edit -toolchain=go1.27.4 (use the latest release)"; fi
if [[ -n "$toolchain" ]]; then
    actual="$(go env GOVERSION 2>/dev/null)"
    if [[ "$actual" == "$toolchain" ]]; then pass "the go command switches to $toolchain in this project"
    else fail "the go command runs $actual, not $toolchain" "is GOTOOLCHAIN set to local? check: go env GOTOOLCHAIN"; fi
fi

section "Where am I running?"
if in_ci; then
    skip "container detection"
elif [[ -f /.dockerenv || -f /run/.containerenv || -n "${REMOTE_CONTAINERS:-}${DEVCONTAINER:-}${CODESPACES:-}" ]]; then
    pass "running inside a container"
else
    warn "not running inside a container" \
        "fine if you chose a native Go install; otherwise: devcontainer exec --workspace-folder . bash"
fi

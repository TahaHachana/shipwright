# Stage 1 — Isolated dev environment

section "Dev container"
check_file .devcontainer/devcontainer.json "create it — see task 1.2"
check_grep .devcontainer/devcontainer.json '"(image|build|dockerFile|dockerComposeFile)"' \
    "devcontainer.json says which image (or Dockerfile) to use" 'add an "image" key, e.g. "mcr.microsoft.com/devcontainers/rust:1-bookworm"'

section "Pinned toolchain"
check_file rust-toolchain.toml "create it — see task 1.3"
check_grep rust-toolchain.toml '^\[toolchain\]' "rust-toolchain.toml has a [toolchain] table"
check_grep rust-toolchain.toml '^channel *= *"[^"]+"' "a channel is pinned" 'e.g. channel = "1.99"'
check_grep rust-toolchain.toml 'components *=.*rustfmt' "rustfmt component listed"
check_grep rust-toolchain.toml 'components *=.*clippy' "clippy component listed"
check_run "cargo works with the pinned toolchain" "is rustup installed? run: rustup show" cargo --version
if rustup show active-toolchain 2>/dev/null | grep -q 'rust-toolchain.toml'; then
    pass "rustup picks the toolchain from rust-toolchain.toml"
else
    fail "rustup is not using rust-toolchain.toml" "run: rustup show active-toolchain"
fi

section "Where am I running?"
if in_ci; then
    skip "container detection"
elif [[ -f /.dockerenv || -f /run/.containerenv || -n "${REMOTE_CONTAINERS:-}${DEVCONTAINER:-}${CODESPACES:-}" ]]; then
    pass "running inside a container"
else
    warn "not running inside a container" \
        "fine if you chose native rustup; otherwise: devcontainer exec --workspace-folder . bash"
fi

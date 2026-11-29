# Stage 1 — Isolated dev environment

section "Dev container"
check_file .devcontainer/devcontainer.json "create it — see task 1.2"
check_grep .devcontainer/devcontainer.json '"(image|build|dockerFile|dockerComposeFile)"' \
    "devcontainer.json says which image (or Dockerfile) to use" 'add an "image" key, e.g. "mcr.microsoft.com/devcontainers/base:bookworm"'

section "Pinned compiler"
check_file cabal.project "create it — see task 1.3"
ghc_version="$(pinned_ghc)"
if [[ "$ghc_version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    pass "cabal.project pins GHC $ghc_version"
else
    fail "cabal.project doesn't pin an exact GHC version" "add a line like: with-compiler: ghc-9.10.3"
fi
if [[ -n "$ghc_version" ]]; then
    if [[ "$("ghc-$ghc_version" --numeric-version 2>/dev/null)" == "$ghc_version" ]]; then
        pass "ghc-$ghc_version is installed"
    else
        fail "ghc-$ghc_version is not installed" "ghcup install ghc $ghc_version"
    fi
fi
check_run "cabal works" "is cabal installed? run: ghcup install cabal --set" cabal --version

section "Where am I running?"
if in_ci; then
    skip "container detection"
elif [[ -f /.dockerenv || -f /run/.containerenv || -n "${REMOTE_CONTAINERS:-}${DEVCONTAINER:-}${CODESPACES:-}" ]]; then
    pass "running inside a container"
else
    warn "not running inside a container" \
        "fine if you chose native GHCup; otherwise: devcontainer exec --workspace-folder . bash"
fi

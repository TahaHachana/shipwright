# Stage 1 — Isolated dev environment

section "Dev container"
check_file .devcontainer/devcontainer.json "create it — see task 1.2"
check_grep .devcontainer/devcontainer.json '"(image|build|dockerFile|dockerComposeFile)"' \
    "devcontainer.json says which image (or Dockerfile) to use" 'e.g. "image": "mcr.microsoft.com/devcontainers/cpp:1-bookworm"'
check_grep .devcontainer/devcontainer.json 'uv' "the container installs uv (for pinned clang-format/clang-tidy later)"

section "Toolchain"
check_run "a C++ compiler works (c++ --version)" "install GCC or Clang" c++ --version
version="$(cmake --version 2>/dev/null | sed -n 's/^cmake version \([0-9]*\.[0-9]*\).*/\1/p')"
if [[ -n "$version" ]] && [[ "$(printf '%s\n' 3.25 "$version" | sort -V | head -n 1)" == 3.25 ]]; then
    pass "CMake $version (3.25 or newer)"
else
    fail "CMake ${version:-is missing}: 3.25 or newer is needed" "use the dev container, or install CMake from cmake.org"
fi

section "Where am I running?"
if in_ci; then
    skip "container detection"
elif [[ -f /.dockerenv || -f /run/.containerenv || -n "${REMOTE_CONTAINERS:-}${DEVCONTAINER:-}${CODESPACES:-}" ]]; then
    pass "running inside a container"
else
    warn "not running inside a container" \
        "fine if your own compiler and CMake are recent enough; otherwise: devcontainer exec --workspace-folder . bash"
fi

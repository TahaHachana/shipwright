# Stage 1 — Isolated dev environment

section "Dev container"
check_file .devcontainer/devcontainer.json "create it — see task 1.2"
check_grep .devcontainer/devcontainer.json '"(image|build|dockerFile|dockerComposeFile)"' \
    "devcontainer.json says which image (or Dockerfile) to use" 'e.g. "image": "mcr.microsoft.com/devcontainers/base:bookworm"'
check_grep .devcontainer/devcontainer.json 'astral\.sh/uv|uv' "the container installs uv"

section "Pinned Python"
check_run "uv is installed" "https://docs.astral.sh/uv/getting-started/installation/" uv --version
check_file .python-version "uv python pin 3.15"
pinned="$(tr -d '[:space:]' <.python-version 2>/dev/null)"
if [[ "$pinned" =~ ^3\.[0-9]+(\.[0-9]+)?$ ]]; then pass ".python-version pins a CPython release ($pinned)"
else fail ".python-version should contain a version like 3.15" "uv python pin 3.15"; fi
if [[ -n "$pinned" ]]; then
    actual="$(uv run --quiet --no-project python -c 'import platform; print(platform.python_version())' 2>/dev/null)"
    if [[ "$actual" == "$pinned" || "$actual" == "$pinned".* ]]; then pass "uv runs Python $actual here"
    else fail "uv runs Python ${actual:-?}, not $pinned" "uv python install"; fi
fi

section "Where am I running?"
if in_ci; then
    skip "container detection"
elif [[ -f /.dockerenv || -f /run/.containerenv || -n "${REMOTE_CONTAINERS:-}${DEVCONTAINER:-}${CODESPACES:-}" ]]; then
    pass "running inside a container"
else
    warn "not running inside a container" \
        "fine if you chose a native uv install; otherwise: devcontainer exec --workspace-folder . bash"
fi

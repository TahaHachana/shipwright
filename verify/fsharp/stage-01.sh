# Stage 1 — Isolated dev environment

section "Dev container"
check_file .devcontainer/devcontainer.json "create it — see task 1.2"
check_grep .devcontainer/devcontainer.json '"(image|build|dockerFile|dockerComposeFile)"' \
    "devcontainer.json says which image (or Dockerfile) to use" 'e.g. "image": "mcr.microsoft.com/devcontainers/dotnet:1-10.0"'

section "Pinned SDK"
check_file global.json "dotnet new globaljson (task 1.3)"
check_grep global.json '"version" *: *"[0-9]+\.[0-9]+\.[0-9]+"' "global.json names an SDK version"
check_grep global.json '"rollForward" *:' "global.json says which newer SDKs are acceptable (rollForward)"
check_run "a matching SDK is installed (dotnet --version)" \
    "install an SDK that global.json accepts: https://dot.net" dotnet --version

section "Where am I running?"
if in_ci; then
    skip "container detection"
elif [[ -f /.dockerenv || -f /run/.containerenv || -n "${REMOTE_CONTAINERS:-}${DEVCONTAINER:-}${CODESPACES:-}" ]]; then
    pass "running inside a container"
else
    warn "not running inside a container" \
        "fine if you chose a native SDK install; otherwise: devcontainer exec --workspace-folder . bash"
fi

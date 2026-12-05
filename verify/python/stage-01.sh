# Stage 1 — Development environment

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

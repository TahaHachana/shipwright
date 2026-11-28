# Stage 9 — Continuous integration

check_python_project
ci=.github/workflows/ci.yml

section "Workflow"
check_file "$ci" "create it — see task 9.1"
check_grep "$ci" 'pull_request' "runs on pull requests"
check_grep "$ci" 'setup-uv' "installs uv"
check_grep "$ci" 'ruff format' "checks formatting"
check_grep "$ci" 'ruff check' "runs ruff"
check_grep "$ci" 'mypy' "runs mypy"
check_grep "$ci" 'pytest' "runs the tests"
check_grep "$ci" 'windows-latest' "tests on Windows"
check_grep "$ci" 'macos-latest' "tests on macOS"
oldest="$(sed -n 's/^requires-python *= *">=\([0-9.]*\)".*/\1/p' pyproject.toml)"
if [[ -n "$oldest" ]] && grep -q "\"$oldest\"" "$ci"; then pass "tests the oldest supported Python ($oldest)"
else fail "the matrix does not include Python ${oldest:-?}" "test every version from requires-python up"; fi
check_grep "$ci" 'UV_LOCKED|--locked' "fails if uv.lock is out of date"
if command -v actionlint >/dev/null; then
    check_run "actionlint is happy" "fix the problems above" actionlint "$ci"
else
    skip "actionlint (not installed)"
fi
check_grep README.md 'badge\.svg' "README shows a CI badge"
in_ci || warn "verify cannot see GitHub: open the Actions tab and make sure the run is green"
warn_uncommitted

# Stage 9 — Continuous integration

check_go_module
ci=.github/workflows/ci.yml

section "Workflow"
check_file "$ci" "create it — see task 9.1"
check_grep "$ci" 'pull_request' "runs on pull requests"
check_grep "$ci" 'gofmt' "checks formatting"
check_grep "$ci" 'go vet' "runs go vet"
check_grep "$ci" 'golangci-lint' "runs golangci-lint"
check_grep "$ci" 'go test' "runs the tests"
check_grep "$ci" 'windows-latest' "tests on Windows"
check_grep "$ci" 'macos-latest' "tests on macOS"
go_line="$(gomod_directive go)"
if grep -q 'GOTOOLCHAIN: *local' "$ci" && grep -q "${go_line%.*}" "$ci"; then
    pass "a job tests the oldest supported Go (${go_line%.*}) with GOTOOLCHAIN=local"
else
    fail "no job tests Go ${go_line%.*} with GOTOOLCHAIN=local" "without GOTOOLCHAIN=local the toolchain line switches to the newer release (task 9.1, hint 3)"
fi
if command -v actionlint >/dev/null; then
    check_run "actionlint is happy" "fix the problems above" actionlint "$ci"
else
    skip "actionlint (not installed)"
fi
check_grep README.md 'badge\.svg' "README shows a CI badge"
in_ci || warn "verify cannot see GitHub: open the Actions tab and make sure the run is green"
warn_uncommitted

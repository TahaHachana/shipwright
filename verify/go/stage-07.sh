# Stage 7 — Code quality

check_go_module

section "Configuration"
check_grep .golangci.yml '^version: *"?2"?' ".golangci.yml uses configuration format v2" "start the file with: version: \"2\""
go_line="$(gomod_directive go)"; toolchain="$(gomod_directive toolchain)"
if [[ -n "$go_line" && -n "$toolchain" && "go$go_line" != "$toolchain" ]] &&
    [[ "$(printf '%s\n' "go$go_line" "$toolchain" | sort -V | head -n 1)" == "go$go_line" ]]; then
    pass "minimum Go version ($go_line) is below the development toolchain ($toolchain)"
else
    fail "the go line should be your oldest supported release, below the toolchain line" "go mod edit -go=1.26.0"
fi

section "Checks"
unformatted="$(gofmt -l . 2>/dev/null)"
if [[ -z "$unformatted" ]]; then pass "gofmt has nothing to change"
else fail "gofmt would change: $(echo "$unformatted" | tr '\n' ' ')" "run: gofmt -w ."; fi
check_run "go vet ./..." "fix the problems above" go vet ./...
if command -v golangci-lint >/dev/null; then
    check_run "golangci-lint run" "fix the problems above" golangci-lint run
else
    fail "golangci-lint is not installed" "https://golangci-lint.run/welcome/install/"
fi

section "Git hook"
if [[ -x .githooks/pre-commit ]]; then pass ".githooks/pre-commit is executable"
else fail ".githooks/pre-commit is missing or not executable" "chmod +x .githooks/pre-commit"; fi
if in_ci; then skip "core.hooksPath"
elif [[ "$(git config core.hooksPath)" == .githooks ]]; then pass "git uses .githooks"
else fail "git is not using .githooks" "git config core.hooksPath .githooks"; fi
warn_uncommitted

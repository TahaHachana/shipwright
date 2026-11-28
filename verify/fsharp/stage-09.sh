# Stage 9 — Continuous integration

check_dotnet_solution
ci=.github/workflows/ci.yml

section "Workflow"
check_file "$ci" "create it — see task 9.1"
check_grep "$ci" 'pull_request' "runs on pull requests"
check_grep "$ci" 'setup-dotnet' "installs the SDK"
check_grep "$ci" 'fantomas --check' "checks formatting"
check_grep "$ci" 'locked-mode' "fails if a lock file is out of date"
check_grep "$ci" 'dotnet test' "runs the tests"
check_grep "$ci" 'windows-latest' "tests on Windows"
check_grep "$ci" 'macos-latest' "tests on macOS"
sdk="$(sed -n 's/.*"version" *: *"\([0-9.]*\)".*/\1/p' global.json | head -n 1)"
if [[ -n "$sdk" ]] && grep -q "$sdk" "$ci" && grep -q '"rollForward": "disable"' "$ci"; then
    pass "a job tests exactly the oldest SDK global.json accepts ($sdk)"
else
    fail "no job pins and tests SDK ${sdk:-?}" "newer SDKs are preinstalled on runners: pin it with rollForward disable (task 9.1, hint 3)"
fi
if command -v actionlint >/dev/null; then
    check_run "actionlint is happy" "fix the problems above" actionlint "$ci"
else
    skip "actionlint (not installed)"
fi
check_grep README.md 'badge\.svg' "README shows a CI badge"
in_ci || warn "verify cannot see GitHub: open the Actions tab and make sure the run is green"
warn_uncommitted

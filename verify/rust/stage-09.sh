# Stage 9 — Continuous integration

check_cargo_project
ci=.github/workflows/ci.yml

section "Workflow"
check_file "$ci" "create it — see task 9.1"
check_grep "$ci" 'pull_request' "runs on pull requests"
check_grep "$ci" 'cargo fmt' "checks formatting"
check_grep "$ci" 'cargo clippy' "runs clippy"
check_grep "$ci" 'cargo test' "runs the tests"
check_grep "$ci" 'windows-latest' "tests on Windows"
check_grep "$ci" 'macos-latest' "tests on macOS"
msrv="$(toml_get Cargo.toml rust-version)"
if [[ -n "$msrv" ]] && grep -q -- "$msrv" "$ci"; then pass "a job tests the MSRV ($msrv)"
else fail "no job tests the MSRV${msrv:+ ($msrv)}" "add a job that runs: cargo +$msrv test --workspace"; fi
if command -v actionlint >/dev/null; then
    check_run "actionlint is happy" "fix the problems above" actionlint "$ci"
else
    skip "actionlint (not installed)"
fi
check_grep README.md 'badge\.svg' "README shows a CI badge"
in_ci || warn "verify cannot see GitHub: open the Actions tab and make sure the run is green"
warn_uncommitted

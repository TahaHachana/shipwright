# Stage 6 — The CLI and integration tests

check_cargo_project

section "Binary"
build_cli
if [[ -x "$SLUG_BIN" ]]; then
    section "Behaviour"
    check_output "slug 'Hello, World!'" "hello-world" run_slug "Hello, World!"
    check_output "several arguments are joined" "hello-big-world" run_slug Hello big World
    check_output "reads lines from stdin" $'first-post\nsecond-post' \
        bash -c 'printf "First post\nSecond post\n" | env -u SLUG_SEP -u SLUG_MAX "$0"' "$SLUG_BIN"
    check_output "--sep _ --max 9 --keep-case" "One_Two" run_slug --sep _ --max 9 --keep-case "One Two Three"
    run_slug --sep x text >/dev/null 2>&1; code=$?
    if [[ $code -eq 2 ]]; then pass "invalid --sep exits with code 2"
    else fail "invalid --sep exited with $code, expected 2" "validate --sep with a clap value_parser"; fi
    if run_slug --version 2>/dev/null | grep -q "$(workspace_version)"; then pass "--version prints the version"
    else fail "--version does not print $(workspace_version)" '#[command(version)]'; fi
fi

section "Integration tests"
if compgen -G "$CLI_DIR/tests/*.rs" >/dev/null; then pass "CLI tests live in $CLI_DIR/tests/"
else fail "no test files in $CLI_DIR/tests/" "create $CLI_DIR/tests/cli.rs (task 6.3)"; fi
check_run "cargo test --workspace" "fix the failing tests above" cargo test --quiet --workspace
warn_uncommitted

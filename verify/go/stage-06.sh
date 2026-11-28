# Stage 6 — The CLI and integration tests

check_go_module

section "Binary"
build_cli
if [[ -x "$SLUG_BIN" ]]; then
    section "Behaviour"
    check_output "slug 'Hello, World!'" "hello-world" run_slug "Hello, World!"
    check_output "several arguments are joined" "hello-big-world" run_slug Hello big World
    check_output "reads lines from stdin" $'first-post\nsecond-post' \
        bash -c 'printf "First post\nSecond post\n" | env -u SLUG_SEP -u SLUG_MAX "$0"' "$SLUG_BIN"
    check_output "--sep _ --max 9 --keep-case" "One_Two" run_slug --sep _ --max 9 --keep-case "One Two Three"
    check_output "-s . -m 7 (short flags)" "one.two" run_slug -s . -m 7 "one two three"
    run_slug --sep x text >/dev/null 2>&1; code=$?
    if [[ $code -eq 2 ]]; then pass "invalid --sep exits with code 2"
    else fail "invalid --sep exited with $code, expected 2" "validate the flag with a flag.Value whose Set calls the library"; fi
    run_slug --help >/dev/null 2>&1; code=$?
    if [[ $code -eq 0 ]]; then pass "--help exits with code 0"
    else fail "--help exited with $code" "treat flag.ErrHelp as success"; fi
    if run_slug --version 2>/dev/null | grep -q '^slug '; then pass "--version prints a version"
    else fail "--version does not print 'slug <version>'"; fi
fi

section "Tests"
if compgen -G "cmd/slug/*_test.go" >/dev/null; then pass "the command has tests"
else fail "no tests in cmd/slug/" "create cmd/slug/main_test.go (task 6.3)"; fi
check_run "go test ./..." "fix the failing tests above" go test ./...
warn_uncommitted

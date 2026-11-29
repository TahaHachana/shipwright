# Stage 6 — The CLI and integration tests

check_cabal_package

section "Executable"
build_cli
if [[ -x "$SLUG_BIN" ]]; then
    section "Behaviour"
    check_output "slug 'Hello, World!'" "hello-world" run_slug "Hello, World!"
    check_output "several arguments are joined" "hello-big-world" run_slug Hello big World
    check_output "reads lines from stdin" $'first-post\nsecond-post' \
        bash -c 'printf "First post\nSecond post\n" | env -u SLUG_SEP -u SLUG_MAX "$0"' "$SLUG_BIN"
    check_output "--sep _ --max 9 --keep-case" "One_Two" run_slug --sep _ --max 9 --keep-case "One Two Three"
    check_output "UTF-8 even in the C locale" "creme-brulee" env LC_ALL=C LANG=C "$SLUG_BIN" "Crème Brûlée"
    run_slug --sep x text >/dev/null 2>&1; code=$?
    if [[ $code -eq 2 ]]; then pass "invalid --sep exits with code 2"
    else fail "invalid --sep exited with $code, expected 2" "optparse-applicative's failureCode sets it"; fi
    if run_slug --version 2>/dev/null | grep -qF "$(package_version)"; then pass "--version prints the version"
    else fail "--version does not print $(package_version)" "use version from the Paths_ module (task 6.2)"; fi
fi

section "Integration tests"
if grep -Eq '^[[:space:]]*build-tool-depends:.*:slug' "$(cabal_file)"; then
    pass "a test suite runs the slug executable (build-tool-depends)"
else
    fail "no test suite depends on the slug executable" "add a test-suite with build-tool-depends: $(package_name):slug (task 6.3)"
fi
build_and_test
warn_uncommitted

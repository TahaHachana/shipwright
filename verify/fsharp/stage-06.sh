# Stage 6 — The CLI and integration tests

check_dotnet_solution

section "Binary"
build_cli
if [[ -f "$SLUG_DLL" ]]; then
    section "Behaviour"
    check_output "slug 'Hello, World!'" "hello-world" run_slug "Hello, World!"
    check_output "several arguments are joined" "hello-big-world" run_slug Hello big World
    check_output "reads lines from stdin" $'first-post\nsecond-post' \
        bash -c 'printf "First post\nSecond post\n" | env -u SLUG_SEP -u SLUG_MAX dotnet "$0"' "$SLUG_DLL"
    check_output "--sep _ --max 9 --keep-case" "One_Two" run_slug --sep _ --max 9 --keep-case "One Two Three"
    check_output "-s . -m 7 (short options)" "one.two" run_slug -s . -m 7 "one two three"
    for args in "--sep x text" "--max -1 text" "--nope"; do
        # shellcheck disable=SC2086
        run_slug $args >/dev/null 2>&1; code=$?
        if [[ $code -eq 2 ]]; then pass "slug $args exits with code 2"
        else fail "slug $args exited with $code, expected 2" "usage errors must exit with 2 (task 6.2)"; fi
    done
    run_slug -h >/dev/null 2>&1; code=$?
    if [[ $code -eq 0 ]]; then pass "-h exits with code 0"
    else fail "-h exited with $code" "Argu: [<HelpFlags(\"--help\", \"-h\")>]"; fi
    if run_slug --version 2>/dev/null | grep -qE '^slug [0-9]'; then pass "--version prints the version"
    else fail "--version does not print 'slug <version>'"; fi
fi

section "Tests"
check_grep tests/Slug.Tests/Slug.Tests.fsproj 'Slug\.Cli\.fsproj' "the tests reference the CLI project"
check_run "dotnet test" "fix the failing tests above" dotnet test --nologo --verbosity quiet
warn_uncommitted

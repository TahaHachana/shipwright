# Stage 6 — The CLI and integration tests

check_cmake_project
check_grep vcpkg.json '"cli11"' "CLI11 comes from vcpkg"
configure_and_build
SLUG_BIN="$(slug_binary)"

if [[ -n "$SLUG_BIN" ]]; then
    section "Behaviour"
    check_output "slug 'Hello, World!'" "hello-world" run_slug "Hello, World!"
    check_output "several arguments are joined" "hello-big-world" run_slug Hello big World
    check_output "reads lines from stdin" $'first-post\nsecond-post' \
        bash -c 'printf "First post\nSecond post\n" | env -u SLUG_SEP -u SLUG_MAX "$0"' "$SLUG_BIN"
    check_output "--sep _ --max 9 --keep-case" "One_Two" run_slug --sep _ --max 9 --keep-case "One Two Three"
    check_output "-s . -m 7 (short options)" "one.two" run_slug -s . -m 7 "one two three"
    check_output "options after the text" "one_two" run_slug "one two" --sep _
    for args in "--sep x text" "--max -1 text" "--nope"; do
        # shellcheck disable=SC2086
        run_slug $args >/dev/null 2>&1; code=$?
        if [[ $code -eq 2 ]]; then pass "slug $args exits with code 2"
        else fail "slug $args exited with $code, expected 2" "usage errors must exit with 2 (task 6.2)"; fi
    done
    run_slug -h >/dev/null 2>&1; code=$?
    if [[ $code -eq 0 ]]; then pass "-h exits with code 0"; else fail "-h exited with $code"; fi
    if run_slug --version 2>/dev/null | grep -qE '^slug [0-9]'; then pass "--version prints the version"
    else fail "--version does not print 'slug <version>'"; fi
else
    fail "no program named slug was built"
fi

section "Tests"
names="$(ctest --test-dir "$BUILD" -N 2>/dev/null)"
if grep -qi 'cli' <<<"$names"; then pass "ctest has CLI tests"
else fail "no CLI tests registered with ctest" "see cli_test() in task 6.3"; fi
check_run "ctest passes" "fix the failing tests above" ctest --test-dir "$BUILD" --output-on-failure
warn_uncommitted

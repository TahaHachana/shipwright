# Stage 5 — Using libraries

check_cmake_project

section "The dependency"
check_grep CMakeLists.txt 'FetchContent_Declare' "the dependency is declared with FetchContent"
if grep -Eq 'URL_HASH|GIT_TAG +[0-9a-f]{40}' CMakeLists.txt; then
    pass "the download is pinned and verified (URL_HASH or a full commit hash)"
else
    fail "the download is not verified" "add URL_HASH SHA256=... (task 5.2)"
fi
check_grep README.md '[Aa]ny[Aa]scii' "the README credits anyascii (its license requires the notice)"

section "Behaviour (all spec vectors, including Unicode)"
configure_and_build
probe_spec "the library matches the full spec" 1
check_run "ctest passes" "fix the failing tests above (did you remove the unicode skip?)" \
    ctest --test-dir "$BUILD" --output-on-failure
warn_uncommitted

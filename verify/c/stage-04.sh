# Stage 4 — Tests

check_cmake_project

section "Test layout"
check_grep CMakeLists.txt 'include\(CTest\)' "CMakeLists.txt enables testing with CTest"
check_grep CMakeLists.txt 'PROJECT_IS_TOP_LEVEL' "tests are only added when slug is the top-level project"
check_file tests/CMakeLists.txt "tests get their own CMakeLists.txt (task 4.1)"
if cmp -s tests/data/vectors.json "$SHIPWRIGHT_ROOT/src/spec/vectors.json"; then
    pass "tests/data/vectors.json matches the official spec"
else
    fail "tests/data/vectors.json is missing or differs from the spec" "download it again (task 4.3) and don't edit it"
fi

section "Running the tests"
configure_and_build
count="$(ctest --test-dir "$BUILD" -N 2>/dev/null | sed -n 's/^Total Tests: \([0-9]*\).*/\1/p')"
if [[ "${count:-0}" -ge 1 ]]; then pass "ctest finds $count test(s)"
else fail "ctest finds no tests" "add_test(NAME ... COMMAND ...) in tests/CMakeLists.txt"; fi
check_run "ctest passes" "fix the failing tests above" ctest --test-dir "$BUILD" --output-on-failure
warn_uncommitted

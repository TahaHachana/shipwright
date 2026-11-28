# Stage 4 — Unit tests

check_go_module

section "Test layout"
if grep -lqs '^package slug$' ./*_test.go; then pass "internal tests (package slug)"
else fail "no internal test file" "slug_internal_test.go with package slug can test unexported code (task 4.1)"; fi
if grep -lqs '^package slug_test$' ./*_test.go; then pass "external tests (package slug_test)"
else fail "no external test file" "slug_test.go with package slug_test sees only the public API (task 4.2)"; fi
if grep -qs '^func Example' ./*_test.go; then pass "Example functions exist"
else fail "no Example functions" "add example_test.go (task 4.3)"; fi
if cmp -s testdata/vectors.json "$SHIPWRIGHT_ROOT/src/spec/vectors.json"; then
    pass "testdata/vectors.json matches the official spec"
else
    fail "testdata/vectors.json is missing or differs from the spec" "download it again (task 4.2) and don't edit it"
fi

section "Running the tests"
check_run "go test ./..." "fix the failing tests above" go test ./...
example_output="$(go test -run '^Example' -v . 2>/dev/null)"
if grep -q -- '--- PASS: Example' <<<"$example_output"; then pass "Example functions run and pass"
else fail "no passing Example functions" "each needs an // Output: comment to be run"; fi
warn_uncommitted

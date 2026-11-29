# Stage 4 — Tests

check_cabal_package

section "Test layout"
if grep -q '^test-suite ' "$(cabal_file)"; then pass "the package has a test suite"
else fail "no test-suite in $(cabal_file)" "add one — see task 4.1"; fi
if cmp -s test/data/vectors.json "$SHIPWRIGHT_ROOT/src/spec/vectors.json"; then
    pass "test/data/vectors.json matches the official spec"
else
    fail "test/data/vectors.json is missing or differs from the spec" "download it again (task 4.3) and don't edit it"
fi
if depends_on '^library$' 'hspec|aeson|QuickCheck|tasty|HUnit|doctest-parallel'; then
    fail "a test library is a dependency of the library" "test-only packages belong in the build-depends of the test-suite"
else
    pass "test-only packages are not dependencies of the library"
fi

section "Running the tests"
build_and_test
if grep -Eq 'Examples: [1-9]' "$TEST_LOG" && ! grep -Eq 'Examples: [0-9]+ +Tried: 0' "$TEST_LOG"; then
    pass "the doctests run the >>> examples"
else
    fail "no doctests ran" "add a doctests test-suite with doctest-parallel (task 4.4)"
fi
warn_uncommitted

# Stage 4 — Unit tests

check_cargo_project
pkg="$(lib_package)"

section "Test layout"
check_grep "$LIB_DIR/src/lib.rs" '#\[cfg\(test\)\]' "lib.rs has a #[cfg(test)] unit test module"
if compgen -G "$LIB_DIR/tests/*.rs" >/dev/null; then pass "integration tests live in $LIB_DIR/tests/"
else fail "no test files in $LIB_DIR/tests/" "create $LIB_DIR/tests/vectors.rs (task 4.3)"; fi
if cmp -s "$LIB_DIR/tests/data/vectors.json" "$SHIPWRIGHT_ROOT/src/spec/vectors.json"; then
    pass "$LIB_DIR/tests/data/vectors.json matches the official spec"
else
    fail "$LIB_DIR/tests/data/vectors.json is missing or differs from the spec" "download it again (task 4.3) and don't edit it"
fi
if toml_section "$LIB_DIR/Cargo.toml" dependencies | grep -Eq '^serde(_json)? *='; then
    fail "serde is a normal dependency" "test-only crates belong under [dev-dependencies]: cargo add --dev serde_json"
else
    pass "test-only crates are not normal dependencies"
fi

section "Running the tests"
check_run "cargo test -p $pkg" "fix the failing tests above" cargo test --quiet -p "$pkg"
doc_output="$(cargo test --quiet -p "$pkg" --doc 2>/dev/null)"
if grep -Eq 'test result: ok\. [1-9]' <<<"$doc_output"; then
    pass "at least one doc test runs"
else
    fail "no passing doc tests" "add an example in a /// comment with a \`\`\` code block (task 4.4)"
fi
warn_uncommitted

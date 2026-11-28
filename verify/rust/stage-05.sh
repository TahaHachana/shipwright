# Stage 5 — Using libraries

check_cargo_project

section "Dependencies"
if toml_section "$LIB_DIR/Cargo.toml" dependencies | grep -Eq '^(deunicode|any_ascii|unidecode) *='; then
    pass "a transliteration crate is a dependency of the library"
else
    fail "no transliteration crate in [dependencies]" "cargo add -p $(lib_package) deunicode"
fi
check_file Cargo.lock "run cargo build to create it"
check_tracked Cargo.lock "this workspace ships a binary, so commit Cargo.lock"

section "Behaviour (all spec vectors, including Unicode)"
probe_spec "slugify matches the full spec" 1
check_run "cargo test --workspace" "fix the failing tests above (did you remove the unicode filter?)" cargo test --quiet --workspace
warn_uncommitted

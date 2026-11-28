# Stage 3 — The library

check_cargo_project

section "API & docs"
check_grep "$LIB_DIR/src/lib.rs" '^#!\[deny\(missing_docs\)\]' "lib.rs denies missing docs" 'add #![deny(missing_docs)] at the top of lib.rs'
check_grep "$LIB_DIR/src/lib.rs" 'pub fn slugify\(' "pub fn slugify exists"
check_grep "$LIB_DIR/src/lib.rs" 'pub fn slugify_with\(' "pub fn slugify_with exists"
check_grep "$LIB_DIR/src/lib.rs" 'pub struct Options' "pub struct Options exists"
check_run "cargo doc builds without warnings" "every public item needs a /// doc comment" \
    env RUSTDOCFLAGS="-D warnings" cargo doc --quiet --no-deps -p "$(lib_package)"

section "Behaviour (spec vectors, ASCII only)"
probe_spec "slugify matches the spec for ASCII input" 0
warn_uncommitted

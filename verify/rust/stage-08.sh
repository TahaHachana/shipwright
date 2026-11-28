# Stage 8 — Documentation & community files

check_cargo_project

section "Files"
check_grep CHANGELOG.md '^## \[Unreleased\]' "CHANGELOG.md has an [Unreleased] section" "follow keepachangelog.com"
check_file CONTRIBUTING.md
check_file CODE_OF_CONDUCT.md
check_file SECURITY.md
check_grep README.md '^```(console|sh|shell|bash)' "README shows how to use the CLI"
check_grep README.md '^```rust' "README shows how to use the library"
check_grep README.md '^## License' "README has a License section"

section "API docs"
check_run "cargo doc --workspace (warnings are errors)" "fix the rustdoc warnings above" \
    env RUSTDOCFLAGS="-D warnings" cargo doc --quiet --workspace --no-deps
check_run "doc tests pass" "fix the examples in your doc comments" cargo test --quiet --workspace --doc
warn_uncommitted

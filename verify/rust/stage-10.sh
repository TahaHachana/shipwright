# Stage 10 — Packaging & publishing

check_cargo_project
pkg="$(lib_package)"

section "Names"
if [[ "$pkg" != slug ]]; then pass "library package has a unique name ($pkg)"
else fail "the package name 'slug' is already taken on crates.io" "rename it, e.g. yourhandle-slug, and keep [lib] name = \"slug\""; fi
if toml_section "$LIB_DIR/Cargo.toml" lib | grep -Eq '^name *= *"slug"'; then pass "the library is still imported as slug"
else warn "[lib] name is not \"slug\"" "users and your CLI will have to write use ${pkg//-/_}::..."; fi

section "Metadata"
for dir in "$LIB_DIR" "$CLI_DIR"; do
    for key in description license repository; do
        check_grep "$dir/Cargo.toml" "^$key(\\.workspace)? *=" "$dir: $key"
    done
    check_grep "$dir/Cargo.toml" '^(keywords|categories)' "$dir: keywords/categories help people find it"
    check_file "$dir/README.md"
    if [[ -e "$dir/LICENSE-MIT" || -e "$dir/LICENSE" ]]; then pass "$dir: license text is shipped in the package"
    else fail "$dir: license text is not in the package" "ln -s ../../LICENSE-MIT ../../LICENSE-APACHE $dir/"; fi
done
if grep -E 'path *= *"\.\./slug"' "$CLI_DIR/Cargo.toml" | grep -q 'version *='; then
    pass "the CLI's path dependency also has a version"
else
    fail "the CLI's path dependency has no version" 'crates.io needs one: { version = "0.1.0", path = "../slug" }'
fi

section "Dry run"
check_run "cargo publish --workspace --dry-run" "fix the packaging errors above" \
    cargo publish --quiet --workspace --dry-run --allow-dirty
warn_uncommitted

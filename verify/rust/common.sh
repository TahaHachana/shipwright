# Rust-specific helpers for the verify scripts. Sourced after lib.sh.

LIB_DIR=crates/slug
CLI_DIR=crates/slug-cli

# toml_get <file> <key>: first `key = "value"` in the file (good enough for
# package names and versions, which come first in their section).
toml_get() {
    sed -n "s/^$2 *= *\"\\([^\"]*\\)\".*/\\1/p" "$1" 2>/dev/null | head -n 1
}

# toml_section <file> <section>: the lines of one [section], without the header.
toml_section() {
    awk -v want="[$2]" '
        /^\[/ { inside = ($0 == want); next }
        inside
    ' "$1" 2>/dev/null
}

lib_package() { toml_get "$LIB_DIR/Cargo.toml" name; }
workspace_version() { toml_get Cargo.toml version; }

check_cargo_project() {
    if [[ -f Cargo.toml && -f "$LIB_DIR/Cargo.toml" ]]; then
        pass "Cargo workspace with $LIB_DIR found"
    else
        fail "no Cargo workspace with $LIB_DIR here" "run shipwright-verify from your project's root directory"
        summary
    fi
}

# probe_spec <description> <unicode: 0|1>
# Builds a throwaway crate that depends on your library and runs the
# official vectors from the Shipwright spec against it.
probe_spec() {
    local desc="$1" unicode="$2" dir="$SHIPWRIGHT_TMP/probe" pkg
    pkg="$(lib_package)"
    mkdir -p "$dir/src"
    cp "$SHIPWRIGHT_ROOT/verify/rust/probe/main.rs" "$dir/src/main.rs"
    cat >"$dir/Cargo.toml" <<TOML
[package]
name = "shipwright-probe"
version = "0.0.0"
edition = "2024"
publish = false

[dependencies]
$pkg = { path = "$PWD/$LIB_DIR" }
serde = { version = "1", features = ["derive"] }
serde_json = "1"

[workspace]
TOML
    check_run "$desc" "the lines above show which spec cases your slugify gets wrong" \
        env SHIPWRIGHT_VECTORS="$SHIPWRIGHT_ROOT/src/spec/vectors.json" SHIPWRIGHT_UNICODE="$unicode" \
        CARGO_TARGET_DIR="${CARGO_TARGET_DIR:-$PWD/target}/shipwright-probe" \
        cargo run --quiet --manifest-path "$dir/Cargo.toml"
}

# build_cli: builds the `slug` binary and sets SLUG_BIN to its path.
build_cli() {
    local target_dir
    target_dir="$(cargo metadata --format-version 1 --no-deps 2>/dev/null |
        sed -n 's/.*"target_directory":"\([^"]*\)".*/\1/p')"
    SLUG_BIN="${target_dir:-target}/debug/slug"
    check_run "the slug binary builds (cargo build --bin slug)" \
        "name the binary target \"slug\" with a [[bin]] section in $CLI_DIR/Cargo.toml" \
        cargo build --quiet --bin slug
}

# run_slug [args...]: run the built CLI with a clean environment for our variables.
run_slug() { env -u SLUG_SEP -u SLUG_MAX "$SLUG_BIN" "$@"; }

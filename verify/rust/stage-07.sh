# Stage 7 — Code quality

check_cargo_project

section "Configuration"
check_grep Cargo.toml '^\[workspace\.lints' "lints are configured once in [workspace.lints]"
for dir in "$LIB_DIR" "$CLI_DIR"; do
    if toml_section "$dir/Cargo.toml" lints | grep -Eq '^workspace *= *true'; then
        pass "$dir inherits the workspace lints"
    else
        fail "$dir does not inherit the workspace lints" "add [lints] workspace = true to $dir/Cargo.toml"
    fi
done
check_grep Cargo.toml '^rust-version *= *"[0-9.]+"' "an MSRV (rust-version) is declared"
check_file rustfmt.toml

section "Checks"
check_run "cargo fmt --check" "run: cargo fmt --all" cargo fmt --all --check
check_run "cargo clippy (warnings are errors)" "fix the lints above" \
    cargo clippy --quiet --workspace --all-targets -- -D warnings

section "Git hook"
if [[ -x .githooks/pre-commit ]]; then pass ".githooks/pre-commit is executable"
else fail ".githooks/pre-commit is missing or not executable" "chmod +x .githooks/pre-commit"; fi
if in_ci; then skip "core.hooksPath"
elif [[ "$(git config core.hooksPath)" == .githooks ]]; then pass "git uses .githooks"
else fail "git is not using .githooks" "git config core.hooksPath .githooks"; fi
warn_uncommitted

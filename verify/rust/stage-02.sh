# Stage 2 — Git repository & project layout

section "Repository"
check_git_repo
if ! in_ci; then
    if git rev-parse --verify -q HEAD >/dev/null; then
        pass "at least one commit"
    else
        fail "no commits yet" "git add -A && git commit -m \"Initial commit\""
    fi
    branch="$(git symbolic-ref --short -q HEAD)"
    if [[ "$branch" == main ]]; then pass "default branch is main"
    else warn "current branch is '$branch', not main" "git branch -m main"; fi
    if git remote get-url origin >/dev/null 2>&1; then pass "remote 'origin' is set ($(git remote get-url origin))"
    else fail "no 'origin' remote" "create the GitHub repo, then: git remote add origin <url> && git push -u origin main"; fi
    if [[ -z "$(git ls-files target)" ]]; then pass "build output (target/) is not committed"
    else fail "target/ is committed" "git rm -r --cached target && git commit"; fi
fi
check_grep .gitignore '^/?target/?$' ".gitignore ignores target/"

section "Community basics"
check_file README.md "every project needs one — see task 2.4"
if [[ -f LICENSE || -f LICENSE.md || ( -f LICENSE-MIT && -f LICENSE-APACHE ) ]]; then
    pass "license text present"
else
    fail "no license file" "add LICENSE-MIT and LICENSE-APACHE (task 2.3)"
fi
check_grep Cargo.toml '^license *= *"[^"]+"' "SPDX license expression in Cargo.toml" 'license = "MIT OR Apache-2.0" under [workspace.package]'
check_file .editorconfig

section "Cargo workspace"
check_grep Cargo.toml '^\[workspace\]' "Cargo.toml declares a [workspace]"
check_file "$LIB_DIR/Cargo.toml" "cargo new --lib crates/slug"
check_file "$LIB_DIR/src/lib.rs"
check_file "$CLI_DIR/Cargo.toml" "cargo new crates/slug-cli"
check_file "$CLI_DIR/src/main.rs"
check_run "cargo build --workspace" "fix the build errors above" cargo build --quiet --workspace
warn_uncommitted

# Stage 7 — Code quality

<div class="stage-goal">

**Goal:** formatting and linting enforced by configuration in the repository, a
declared minimum supported Rust version (MSRV), and a git hook that catches
problems before they're committed.

**Why it matters:** in a project with many contributors, tools should settle
style questions, not reviewers. Settings committed to the repository apply to
everyone, and contributors see the same warnings you do.

</div>

## Task 7.1 — Formatting

Run `cargo fmt` on the workspace. Add a `rustfmt.toml` with your settings. Use
only options that work on **stable** rustfmt, so contributors don't need nightly.

- [ ] `cargo fmt --all --check` passes

<details class="hint">
<summary>Hint 1</summary>

Most Rust projects use the defaults, and that's a good choice. A small
`rustfmt.toml` still documents the edition and line endings explicitly. See
[the configuration list](https://rust-lang.github.io/rustfmt/) and filter by
"stable".

</details>

<details class="solution">
<summary>Solution</summary>

```toml
{{#include ../../solutions/rust/07-code-quality/rustfmt.toml}}
```

</details>

## Task 7.2 — Lints, configured once

Configure lints for the whole workspace in the root `Cargo.toml` and make both
crates inherit them:

- forbid `unsafe` code (this project doesn't need any),
- warn on `missing_debug_implementations` and `unreachable_pub`,
- enable clippy's **pedantic** group, then allow the lints you find to be noise.

Then fix whatever clippy reports.

- [ ] `cargo clippy --workspace --all-targets -- -D warnings` passes

<details class="hint">
<summary>Hint 1 — where lints go</summary>

`[workspace.lints.rust]` and `[workspace.lints.clippy]` in the root manifest,
plus `[lints] workspace = true` in each crate. A group like `pedantic` needs
`priority = -1`, so individual lint settings can override it.

</details>

<details class="hint">
<summary>Hint 2 — what pedantic will say</summary>

It should flag the builder methods that return `Self`: if a caller writes
`options.max_len(5);` and ignores the result, nothing happens. `#[must_use]`
turns that silent mistake into a warning. This is a real improvement found by a
lint.

</details>

<details class="solution">
<summary>Solution</summary>

```toml
{{#include ../../solutions/rust/07-code-quality/Cargo.toml}}
```

In both `crates/*/Cargo.toml`:

```toml
[lints]
workspace = true
```

And in `lib.rs`, `#[must_use]` on `Options::max_len` and `Options::keep_case`.

</details>

## Task 7.3 — Declare and verify an MSRV

Your `rust-toolchain.toml` pins the version *you* develop with, but users may
build with older compilers. Declare the oldest Rust version you support with
`rust-version`, and **prove** it builds there.

- [ ] `rust-version` is set in `[workspace.package]` and inherited by both crates
- [ ] `cargo +<msrv> test --workspace` passes

<details class="hint">
<summary>Hint 1 — finding the number</summary>

Your floor is the highest of: your edition's requirement (edition 2024 needs
1.85), any newer language or library features you use, and your dependencies'
`rust-version`s. List those with:

```sh
cargo metadata --format-version 1 | jq -r '.packages[] | select(.rust_version) | "\(.rust_version) \(.name)"' | sort -V | tail
```

</details>

<details class="hint">
<summary>Hint 2 — testing it</summary>

`rustup toolchain install 1.85 --profile minimal`, then `cargo +1.85 test`. The
`+toolchain` argument overrides `rust-toolchain.toml` for one command. With
`resolver = "3"`, Cargo also prefers dependency versions compatible with your
`rust-version` when it updates the lockfile.

</details>

<details class="solution">
<summary>Solution</summary>

`rust-version = "1.85"` in `[workspace.package]` (shown above), and
`rust-version.workspace = true` in both crates.

```sh
rustup toolchain install 1.85 --profile minimal
cargo +1.85 test --workspace
```

Raising the MSRV later is allowed, but announce it in the changelog. Many Rust
projects treat it as a minor-version change.

</details>

## Task 7.4 — A pre-commit hook everyone can use

Git hooks live in `.git/hooks/`, which isn't committed. Store yours in a
committed `.githooks/` directory instead, and point git at it. The hook should run
the format check and clippy.

- [ ] `.githooks/pre-commit` is executable and committed
- [ ] `git config core.hooksPath` prints `.githooks`
- [ ] a badly formatted file makes `git commit` fail

<details class="hint">
<summary>Hint 1</summary>

A hook is any executable file named after the hook. If it exits non-zero, the
commit is aborted. `git commit --no-verify` skips hooks in an emergency.
`core.hooksPath` is a per-clone setting, so tell contributors about it in
`CONTRIBUTING.md` (next stage).

</details>

<details class="solution">
<summary>Solution</summary>

`.githooks/pre-commit`:

```sh
{{#include ../../solutions/rust/07-code-quality/.githooks/pre-commit}}
```

```sh
chmod +x .githooks/pre-commit
git config core.hooksPath .githooks
git add -A && git commit -m "Enforce formatting, lints and MSRV"
```

Keep hooks fast: if they take a minute, people disable them. Tests run in CI.

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify rust 7
```

</div>

## Going further

- [`pre-commit`](https://pre-commit.com) and [`lefthook`](https://github.com/evilmartians/lefthook)
  manage hooks for polyglot repositories.
- Try `cargo clippy -- -W clippy::nursery` to see experimental lints.
- [`cargo-msrv`](https://github.com/foresterre/cargo-msrv) finds your MSRV by
  bisecting Rust versions.

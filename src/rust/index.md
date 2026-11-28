# Rust track

In this track you build `slug` in Rust and ship it: a library on
[crates.io](https://crates.io), a CLI with prebuilt binaries on GitHub
Releases, CI on three operating systems, and a maintenance routine.

## Before you start

You should be comfortable with basic Rust: structs, `impl` blocks, `Result`
and `?`, iterators, and modules. If not, [the Rust Book](https://doc.rust-lang.org/book/)
chapters 1–9 are enough.

You need git, a GitHub account, and either a container engine with the dev
container CLI (see [the background chapter](../common/devcontainers.md)) or
[rustup](https://rustup.rs) installed natively.

## The ecosystem at a glance

| Concern | Rust tool |
|---------|-----------|
| Toolchain manager | `rustup`, pinned per project by `rust-toolchain.toml` |
| Build tool & package manager | `cargo` |
| Manifest / lockfile | `Cargo.toml` / `Cargo.lock` |
| Multi-package repositories | Cargo **workspaces** |
| Formatter / linter | `rustfmt` / `clippy` |
| Test framework | built in: `#[test]`, `tests/` directory, doc tests |
| API docs | `rustdoc` (`cargo doc`); hosted automatically on [docs.rs](https://docs.rs) |
| Package registry | [crates.io](https://crates.io) |
| Supply-chain checks | `cargo audit`, `cargo deny` |

## Stages

| # | Stage | You will learn |
|---|-------|----------------|
| 1 | [Isolated dev environment](01-dev-environment.md) | dev containers, pinning the toolchain |
| 2 | [Git repository & project layout](02-project-init.md) | `git init`, `.gitignore`, licensing, Cargo workspaces, GitHub |
| 3 | [The library](03-library.md) | public API design, builders, errors, rustdoc |
| 4 | [Unit tests](04-unit-tests.md) | unit tests, integration tests, doc tests, test vectors |
| 5 | [Using libraries](05-dependencies.md) | crates.io, version requirements, lockfiles, git & path deps, audits |
| 6 | [The CLI & integration tests](06-cli.md) | `clap`, exit codes, testing a binary end to end |
| 7 | [Code quality](07-code-quality.md) | rustfmt, clippy, workspace lints, MSRV, git hooks |
| 8 | [Documentation & community files](08-docs.md) | README, CHANGELOG, CONTRIBUTING, SECURITY |
| 9 | [Continuous integration](09-ci.md) | GitHub Actions, matrices, caching, MSRV job |
| 10 | [Packaging & publishing](10-publishing.md) | crate metadata, `cargo publish`, consuming your crate |
| 11 | [Releasing](11-release.md) | SemVer, tags, release workflow, binaries & checksums |
| 12 | [Maintenance](12-maintenance.md) | Dependabot, templates, the issue → PR → release loop |

The reference solution for each stage is in
[`solutions/rust/`](https://github.com/TahaHachana/shipwright/tree/main/solutions/rust)
as a full project snapshot. Compare them with `diff -r` to see exactly what a stage
changes.

# Contributing to slug

Thanks for taking the time to contribute! Bug reports, documentation fixes and
code are all welcome.

## Reporting bugs and asking for features

Open an issue. For bugs, include the exact input, the command or code you ran,
what you expected and what you got, plus `slug --version` and `rustc --version`.

## Development setup

The easiest way to get the right toolchain is the dev container:

```sh
devcontainer up --workspace-folder .
devcontainer exec --workspace-folder . bash
```

Or install Rust with [rustup](https://rustup.rs); `rust-toolchain.toml` selects
the right version automatically.

Then enable the git hooks once:

```sh
git config core.hooksPath .githooks
```

## Before you open a pull request

```sh
cargo fmt --all
cargo clippy --workspace --all-targets -- -D warnings
cargo test --workspace
```

- Keep pull requests focused: one fix or feature per PR.
- Add tests for any behaviour you change.
- Add a line under `## [Unreleased]` in `CHANGELOG.md` for user-visible changes.
- Write commit messages in the imperative mood: "Add --max option", not "Added…".

## Changing the slug rules

The expected behaviour is defined by the shared test vectors in
`crates/slug/tests/data/vectors.json`. If you change a rule, change the vectors
in the same pull request and explain why.

## License

By contributing, you agree that your contributions will be dual licensed under
the MIT and Apache-2.0 licenses, as described in the README.

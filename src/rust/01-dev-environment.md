# Stage 1 — Development environment

<div class="stage-goal">

**Goal:** a project directory with a pinned Rust toolchain, so `cargo` behaves
the same for you, for CI, and for any contributor.

**Why it matters:** the first thing a would-be contributor does is try to build
your project. If that takes an afternoon of guessing versions, many will give up.

</div>

Read [Isolated environments](../common/environments.md) first if toolchain
pinning is new to you.

## Task 1.1 — Install the tools

Install [rustup](https://rustup.rs), Rust's toolchain manager, and the
[GitHub CLI](https://cli.github.com) (`gh`), which you'll use from stage 2 on.

- [ ] `rustup --version` prints a version
- [ ] `gh --version` prints a version

<details class="hint">
<summary>Hint 1</summary>

Install rustup from [rustup.rs](https://rustup.rs) rather than your
distribution's `rust` or `cargo` package: those give you a single, fixed Rust
version, and can't honour a project's pin. Some distributions package rustup
itself, which is fine. `gh` is in most package managers.

</details>

## Task 1.2 — Pin the toolchain

Create a directory `slug` for the project (this is your repository from now on)
and add a `rust-toolchain.toml` that pins:

- a specific stable release (`channel`),
- the `rustfmt`, `clippy` and `rust-analyzer` components.

rustup reads this file automatically in this directory, on any machine with
rustup, including CI.

- [ ] `rustup show active-toolchain` mentions `rust-toolchain.toml`
- [ ] `cargo clippy --version` works

<details class="hint">
<summary>Hint 1</summary>

The file has a single `[toolchain]` table. See the
[rustup book: overrides](https://rust-lang.github.io/rustup/overrides.html#the-toolchain-file).

</details>

<details class="hint">
<summary>Hint 2 — which version?</summary>

Use the current stable release, written without the patch number (`"1.99"`) so
you get the latest patch of it. Check with `rustup check` or on
<https://releases.rs>. A channel of `"stable"` is *not* a pin: it changes every
six weeks.

</details>

<details class="hint">
<summary>Hint 3 — nothing gets installed?</summary>

`rustup toolchain install` with no argument installs the project's *active*
toolchain, the one `rust-toolchain.toml` names, with its components. Run it
once after writing the file. Relying on rustup to install a missing toolchain
the first time you run `cargo` still works, but is deprecated.

</details>

<details class="solution">
<summary>Solution</summary>

`rust-toolchain.toml`:

```toml
{{#include ../../solutions/rust/01-dev-environment/rust-toolchain.toml}}
```

```sh
mkdir slug && cd slug
$EDITOR rust-toolchain.toml
rustup toolchain install
rustup show active-toolchain
```

`profile = "minimal"` skips the offline docs. `rust-analyzer` is the language
server: point your editor at the one rustup installed, and it always matches
the pinned compiler. When you update the pin later, do it in its own commit
("Update Rust to 1.100"), so it's easy to spot if something breaks.

</details>

## Check your work

<div class="checkpoint">

Install the checker (see [How to use this book](../how-to-use.md#installing-the-checker)),
then from the project root:

```sh
shipwright-verify rust 1
```

</div>

## Going further

- `rustup override set` pins a toolchain for one directory without a file. Why
  is the file better for a shared project?
- Read about [`rust-version`](https://doc.rust-lang.org/cargo/reference/rust-version.html)
  in `Cargo.toml`: the *oldest* Rust your crate supports, as opposed to the one
  you develop with. You'll set it in stage 7.

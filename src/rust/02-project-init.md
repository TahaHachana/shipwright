# Stage 2 — Git repository & project layout

<div class="stage-goal">

**Goal:** a git repository containing a Cargo workspace with two crates (the
library and the CLI), a license, a README, and a first commit pushed to GitHub.

**Why it matters:** the layout you choose now is what every contributor will
navigate. A license is what makes the code open source at all. See
[Choosing a license](../common/licensing.md).

</div>

## Task 2.1 — Initialize the repository

In your project directory (inside the container, or natively), create a git
repository whose default branch is `main`, and add:

- a `.gitignore` that ignores Cargo's build directory,
- an `.editorconfig` so every editor uses the same basic settings.

- [ ] `git status` works and shows branch `main`
- [ ] `.gitignore` ignores `/target/`

<details class="hint">
<summary>Hint 1</summary>

`git init -b main`. Cargo puts all build output in `target/` at the workspace
root.

</details>

<details class="hint">
<summary>Hint 2 — what *not* to put in .gitignore</summary>

Ignore what the *project* produces. Your editor's swap files and your OS's
`.DS_Store` belong in your global ignore file
(`git config --global core.excludesFile`), not in every repository.

</details>

<details class="solution">
<summary>Solution</summary>

```sh
git init -b main
```

`.gitignore`:

```gitignore
{{#include ../../solutions/rust/02-project-init/.gitignore}}
```

`.editorconfig` (Helix and Neovim read it natively; Vim needs a plugin):

```ini
{{#include ../../solutions/rust/02-project-init/.editorconfig}}
```

</details>

## Task 2.2 — Create a Cargo workspace

The project ships two things: a **library** that other Rust code can depend on,
and a **binary**. Put them in separate crates of one workspace:

```text
slug/
├── Cargo.toml          ← the workspace
└── crates/
    ├── slug/           ← library crate  (package name: slug)
    └── slug-cli/       ← binary crate   (package name: slug-cli)
```

Share common package settings (version, edition, license) from the workspace so
they are declared once.

- [ ] `cargo build --workspace` succeeds
- [ ] the root `Cargo.toml` has `[workspace]` and `[workspace.package]` tables

<details class="hint">
<summary>Hint 1 — why two crates?</summary>

People who want the library shouldn't have to compile your CLI's dependencies
(argument parsing, etc.). Two packages let you publish both, version them, and
keep the library's dependency list minimal.

</details>

<details class="hint">
<summary>Hint 2</summary>

Write the root `Cargo.toml` first (`[workspace]` with `members = ["crates/*"]`
and `resolver = "3"`), then run `cargo new --lib crates/slug` and
`cargo new crates/slug-cli`. Cargo notices the workspace and makes the new
packages inherit fields with `version.workspace = true` and friends.

</details>

<details class="solution">
<summary>Solution</summary>

Root `Cargo.toml`:

```toml
{{#include ../../solutions/rust/02-project-init/Cargo.toml}}
```

```sh
cargo new --lib crates/slug
cargo new crates/slug-cli
cargo build --workspace
```

`crates/slug/Cargo.toml`, as generated:

```toml
{{#include ../../solutions/rust/02-project-init/crates/slug/Cargo.toml}}
```

`cargo new` inside an existing repository doesn't create a nested git repo,
and it inherits the workspace fields. The build creates `Cargo.lock`. Commit it:
this workspace produces a binary, and the lockfile makes its builds reproducible.
(More on lockfiles in [stage 5](05-dependencies.md).)

</details>

## Task 2.3 — License it

Rust projects conventionally use the dual license `MIT OR Apache-2.0`: users pick
either. Add both license texts and declare the license in your manifest.

- [ ] `LICENSE-MIT` and `LICENSE-APACHE` exist with the full texts
- [ ] `Cargo.toml` declares `license = "MIT OR Apache-2.0"`

<details class="hint">
<summary>Hint 1</summary>

Get canonical texts from [choosealicense.com](https://choosealicense.com/licenses/)
(MIT needs your name and the year) or from any popular crate's repository. The
`license` value is an [SPDX expression](https://spdx.org/licenses/).

</details>

<details class="solution">
<summary>Solution</summary>

`LICENSE-MIT`:

```text
{{#include ../../solutions/rust/02-project-init/LICENSE-MIT}}
```

`LICENSE-APACHE` is the unmodified
[Apache License 2.0 text](https://www.apache.org/licenses/LICENSE-2.0.txt).
Don't fill in the appendix: the appendix is a template for marking your
source files, not part of the license.

`license = "MIT OR Apache-2.0"` already sits in `[workspace.package]` from task
2.2.

</details>

## Task 2.4 — Write a first README

Write a short `README.md`: what the project is, an example, the repository layout,
and a **License** section that also says how contributions are licensed.

- [ ] `README.md` exists and has a License section

<details class="hint">
<summary>Hint 1 — the contribution clause</summary>

Dual-licensed Rust projects use a standard sentence saying that contributions
are dual licensed as well. Without it, contributors could argue their code is
only under one license. Copy it from the
[Rust API guidelines](https://rust-lang.github.io/api-guidelines/necessities.html#crate-and-its-dependencies-have-a-permissive-license-c-permissive).

</details>

<details class="solution">
<summary>Solution</summary>

````markdown
{{#include ../../solutions/rust/02-project-init/README.md}}
````

</details>

## Task 2.5 — Commit and publish on GitHub

Make your first commit and push it to a new **public** GitHub repository named
`slug`.

- [ ] `git log` shows a commit containing all the files above (and `Cargo.lock`)
- [ ] `target/` is **not** committed
- [ ] `git remote get-url origin` points to your GitHub repository

<details class="hint">
<summary>Hint 1</summary>

Look at `git status` before `git add -A`: if `target/` shows up, fix
`.gitignore` first.

</details>

<details class="hint">
<summary>Hint 2</summary>

`gh repo create` can create the repository, add the remote and push in one go.
Run `gh auth login` once first. The dev container has `gh` thanks to the
feature from stage 1.

</details>

<details class="solution">
<summary>Solution</summary>

```sh
git status                # check: no target/
git add -A
git commit -m "Create Cargo workspace with library and CLI crates"
gh auth login
gh repo create slug --public --source . --push
```

Without `gh`: create an empty repository on github.com (no README, no license:
you have those), then:

```sh
git remote add origin git@github.com:YOUR-USER/slug.git
git push -u origin main
```

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify rust 2
```

</div>

## Going further

- Protect `main` with a ruleset now (see
  [Git and GitHub for maintainers](../common/git-and-github.md#protect-main)).
  You'll add required status checks in stage 9.
- Fill in the repository's description and topics on GitHub. They are what
  people see in search results.
- Read the Cargo book on [workspaces](https://doc.rust-lang.org/cargo/reference/workspaces.html).

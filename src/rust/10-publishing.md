# Stage 10 — Packaging & publishing

<div class="stage-goal">

**Goal:** both crates ready for crates.io (unique names, complete metadata,
license files inside the packages), a dry run that builds them from their
packages, and your library used from a separate project.

**Why it matters:** a library on a registry is one `cargo add` away for every
Rust developer. Publishing is also permanent: once a version is up, it can be
*yanked* but never deleted or changed. Packaging carefully is part of the job.
The upload itself, which is optional, comes with the release in stage 11.

</div>

## Task 10.1 — Get unique names

Package names on crates.io are global and first-come, first-served, and `slug`
was taken long ago. Rename the packages to `yourhandle-slug` and
`yourhandle-slug-cli`, but keep:

- the library importable as `slug` (`use slug::slugify`),
- the binary named `slug`.

- [ ] `cargo search yourhandle-slug` finds nothing (the name is free)
- [ ] `cargo test --workspace` still passes without touching any `.rs` file

<details class="hint">
<summary>Hint 1</summary>

The package name is what's registered. The *library target* name is what code
imports, and you can set it with a `[lib]` section: `name = "slug"`.

</details>

<details class="hint">
<summary>Hint 2</summary>

The CLI's dependency key must match the new package name. Since the dependency's
library target is still named `slug`, the CLI's `use slug::…` keeps working.

</details>

## Task 10.2 — Metadata and contents

crates.io needs, and users appreciate: `description`, `license`, `repository`,
`readme`, `keywords` (≤ 5), and `categories` (from
[the official list](https://crates.io/category_slugs)). Also:

- each crate gets its own `README.md`: the crate page shows the crate's
  README, so make it about *that* crate,
- each crate directory must contain the license texts, because only files inside the
  package directory get packaged,
- the CLI's path dependency on the library also needs a `version`, used when
  it's published.

- [ ] `cargo package -p yourhandle-slug --list` shows the README and both licenses, and nothing that shouldn't be there

<details class="hint">
<summary>Hint 1 — licenses in each crate</summary>

Symlinks keep one source of truth: `ln -s ../../LICENSE-MIT crates/slug/`.
Cargo follows them when packaging. (On Windows, git needs
`core.symlinks=true` to check them out as links. Copying the files is fine too.)

</details>

<details class="hint">
<summary>Hint 2 — inheriting from the workspace</summary>

Put `repository` in `[workspace.package]` and write `repository.workspace = true`
in each crate, as you did for `license`.

</details>

<details class="solution">
<summary>Solution for 10.1 and 10.2</summary>

`crates/slug/Cargo.toml`:

```toml
{{#include ../../solutions/rust/10-publishing/crates/slug/Cargo.toml}}
```

`crates/slug-cli/Cargo.toml`:

```toml
{{#include ../../solutions/rust/10-publishing/crates/slug-cli/Cargo.toml}}
```

```sh
for c in slug slug-cli; do
  ln -s ../../LICENSE-MIT ../../LICENSE-APACHE crates/$c/
done
$EDITOR crates/slug/README.md crates/slug-cli/README.md
cargo package -p yourhandle-slug --list
```

Also update the root README's install instructions to `cargo install yourhandle-slug-cli`
and `cargo add yourhandle-slug`.

</details>

## Task 10.3 — Dry run

Rehearse the whole publication without uploading anything:

- [ ] `cargo publish --workspace --dry-run` succeeds

<details class="hint">
<summary>Hint 1</summary>

A dry run packages each crate, then **builds it from the package** in isolation.
This is where "works in my workspace" problems show up: a file outside the package
dir, a path dependency without a version. `--workspace` publishes crates in
dependency order, so the CLI is verified against the packaged library.

</details>

## Task 10.4 — Be your own first user

Outside your repository, create a new binary project `blog-permalinks` that
prints slugified permalinks for a few titles. Depend on your library in two
ways, one at a time:

1. from git, pinned to a commit of your repository (a tag, once stage 11 has
   made one),
2. from a local path to your checkout.

If you publish in stage 11, come back and try the third way: from crates.io.

- [ ] `cargo run` works with each source
- [ ] you used the library *only* through its README. Anything confusing? Fix the README!

<details class="solution">
<summary>Solution</summary>

`Cargo.toml`:

```toml
{{#include ../../solutions/rust/consumer/Cargo.toml}}
```

`src/main.rs`:

```rust,ignore
{{#include ../../solutions/rust/consumer/src/main.rs}}
```

```console
$ cargo run -q
/blog/hello-world
/blog/creme-brulee-a-recipe
/blog/rust-2024-is-here
```

`cargo install --git <url> yourhandle-slug-cli` (or, once published,
`cargo install yourhandle-slug-cli`) does the same for the binary.

</details>

## Check your work

<div class="checkpoint">

From your `slug` project:

```sh
git add -A && git commit -m "Prepare crates for publishing"
shipwright-verify rust 10
```

</div>

## Going further

- `cargo semver-checks` ([repo](https://github.com/obi1kenobi/cargo-semver-checks))
  detects accidental breaking changes against the last published version.
- Read [the Cargo publishing guide](https://doc.rust-lang.org/cargo/reference/publishing.html)
  and the `include` / `exclude` manifest keys.
- Set up an alternative registry or a private mirror (e.g. with
  [kellnr](https://kellnr.io)) to see how companies host internal crates.

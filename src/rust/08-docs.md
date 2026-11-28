# Stage 8 — Documentation & community files

<div class="stage-goal">

**Goal:** a README that sells and teaches the project, a changelog ready for the
first release, and the files that tell people how to contribute, how to behave,
and how to report security issues.

**Why it matters:** documentation decides whether anyone ever uses your code.
Community files decide whether they ever contribute. See
[Open source hygiene](../common/open-source-hygiene.md).

</div>

## Task 8.1 — API docs without warnings

Build the API documentation for the workspace with warnings turned into errors.
Fix broken intra-doc links (`` [`Options`] ``) and anything else rustdoc
reports. Look at the result in a browser.

- [ ] `RUSTDOCFLAGS="-D warnings" cargo doc --workspace --no-deps` passes

<details class="hint">
<summary>Hint 1</summary>

`cargo doc --open` opens the docs. Inside a container, open
`target/doc/slug/index.html` from the host instead, since the directory is shared.
Once the crate is published, [docs.rs](https://docs.rs) builds and hosts these
docs automatically.

</details>

## Task 8.2 — Rewrite the README

Turn the stage 2 README into a real front page, in this order: name and pitch, a
one-line example, **Install the CLI**, **Use the CLI** (a terminal session),
**Use the library** (a Rust example), **Minimum supported Rust version**,
**Contributing**, **License**.

- [ ] every command and code block in the README actually works

<details class="hint">
<summary>Hint 1</summary>

For now, install instructions can use git: `cargo install --git <your repo url> slug-cli`.
You'll switch to crates.io in stage 10. Write the Rust example as a complete
`fn main` so that it compiles when copied.

</details>

<details class="solution">
<summary>Solution</summary>

````markdown
{{#include ../../solutions/rust/08-docs/README.md}}
````

</details>

## Task 8.3 — Start a changelog

Create `CHANGELOG.md` in the [Keep a Changelog](https://keepachangelog.com)
format. Everything so far goes under `## [Unreleased]`, grouped under
`### Added`. Write for users, not as a list of commits.

- [ ] `CHANGELOG.md` has an `## [Unreleased]` section describing the features

<details class="solution">
<summary>Solution</summary>

````markdown
{{#include ../../solutions/rust/08-docs/CHANGELOG.md}}
````

</details>

## Task 8.4 — Contributing, conduct, security

Add:

- `CONTRIBUTING.md`: how to report bugs, set up the environment (container and
  native), enable the hooks, and the checks to run before a pull request,
- `CODE_OF_CONDUCT.md`: adopt the Contributor Covenant, with a contact address,
- `SECURITY.md`: supported versions and a **private** reporting channel.

Then enable **Private vulnerability reporting** in your GitHub repository
(Settings → Code security).

- [ ] all three files exist
- [ ] GitHub's *Insights → Community Standards* page is (almost) all green

<details class="hint">
<summary>Hint 1</summary>

GitHub can generate a Code of Conduct from a template on the Community Standards
page. Make sure the contact address is one you actually read.

</details>

<details class="solution">
<summary>Solution</summary>

`CONTRIBUTING.md`:

````markdown
{{#include ../../solutions/rust/08-docs/CONTRIBUTING.md}}
````

`SECURITY.md`:

````markdown
{{#include ../../solutions/rust/08-docs/SECURITY.md}}
````

`CODE_OF_CONDUCT.md`:

````markdown
{{#include ../../solutions/rust/08-docs/CODE_OF_CONDUCT.md}}
````

```sh
git add -A && git commit -m "Add contributor documentation and changelog"
git push
```

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify rust 8
```

</div>

## Going further

- Keep the README example tested: with a crate-level README, add
  `#[doc = include_str!("../README.md")]` on a `#[cfg(doctest)]` item.
- Add `#![doc(html_root_url = ...)]` or crate-level
  [rustdoc attributes](https://doc.rust-lang.org/rustdoc/write-documentation/the-doc-attribute.html).
- Write an `ARCHITECTURE.md` once a project grows past a few files.

# Stage 5 — Using libraries

<div class="stage-goal">

**Goal:** transliterate Unicode with a third-party crate, understand exactly what
you added and how Cargo resolves it, and pass the **full** spec.

**Why it matters:** every dependency is code you ship to your users and must
keep up to date. Open source maintainers choose dependencies carefully, pin them
sensibly, and know how to pull a library from a registry, a git repository, or a
local checkout.

</div>

## Task 5.1 — Choose a crate

You need something that turns `Crème Brûlée` into `Creme Brulee`. Search
[crates.io](https://crates.io) or [lib.rs](https://lib.rs) for
transliteration crates and compare two or three candidates on:

- **license**: compatible with `MIT OR Apache-2.0`?
- **maintenance**: recent releases? open issues answered?
- **adoption**: downloads and reverse dependencies,
- **weight**: how many dependencies does *it* pull in?
- **API fit**: does it do what the spec needs?

- [ ] you can explain your choice in one sentence (put it in the commit message!)

<details class="hint">
<summary>Hint 1</summary>

On crates.io, look at the *Dependencies* and *Dependents* tabs. On lib.rs,
the crate page shows its full dependency tree and size.

</details>

<details class="hint">
<summary>Hint 2</summary>

[`deunicode`](https://crates.io/crates/deunicode) is widely used, has **zero**
dependencies, is licensed under BSD-3-Clause (permissive, and compatible with
`MIT OR Apache-2.0`), and has a one-function API. [`any_ascii`](https://crates.io/crates/any_ascii) is a
good alternative. The reference solution uses `deunicode`.

</details>

## Task 5.2 — Add it, and read what Cargo did

Add the crate as a normal dependency of the **library** (not the workspace, not
the CLI). Then look at what changed:

- [ ] the library's `[dependencies]` lists the crate
- [ ] you can explain what the version requirement in `Cargo.toml` means
- [ ] you can find the exact resolved version in `Cargo.lock`
- [ ] `cargo tree -p slug` shows the dependency

<details class="hint">
<summary>Hint 1 — version requirements</summary>

`deunicode = "1.6.2"` does **not** mean "exactly 1.6.2". It is shorthand for the
caret requirement `^1.6.2`: any SemVer-compatible version `>=1.6.2, <2.0.0`.
`Cargo.lock` records the exact version that was chosen, so everyone builds the
same thing until someone runs `cargo update`. See
[Specifying dependencies](https://doc.rust-lang.org/cargo/reference/specifying-dependencies.html).

</details>

<details class="hint">
<summary>Hint 2 — should Cargo.lock be committed?</summary>

Yes. Cargo's [current guidance](https://doc.rust-lang.org/cargo/faq.html#why-have-cargolock-in-version-control)
is to commit it for all projects, and this workspace builds a binary anyway.
The lockfile is ignored when *others* depend on your library: their own
lockfile decides. Publishing never forces your lock on users.

</details>

<details class="solution">
<summary>Solution</summary>

```sh
cargo add -p slug deunicode
cargo tree -p slug
grep -A2 'name = "deunicode"' Cargo.lock
```

`crates/slug/Cargo.toml`:

```toml
{{#include ../../solutions/rust/05-dependencies/crates/slug/Cargo.toml}}
```

</details>

## Task 5.3 — Use it

Transliterate the input before the existing loop (spec step 1). Then:

- update the unit test that documented the old ASCII-only behaviour,
- remove the `unicode` filter from `tests/vectors.rs`, and the field it used.

- [ ] `cargo test --workspace` passes **all** vectors, Unicode ones included

<details class="hint">
<summary>Hint 1</summary>

`deunicode::deunicode(&str) -> String`. Characters it doesn't know become
`[?]`, which your loop already treats as a separator, exactly as the spec
requires.

</details>

<details class="solution">
<summary>Solution</summary>

The changed part of `slugify_with`:

```rust,ignore
{{#include ../../solutions/rust/05-dependencies/crates/slug/src/lib.rs:111:123}}
    // ... the loop is unchanged, but iterates over `ascii.chars()`
```

```sh
git add -A
git commit -m "Transliterate non-ASCII text with deunicode" \
  -m "deunicode has no dependencies, is widely used and fits in one call."
```

</details>

## Task 5.4 — Dependencies from source

Registries aren't the only source. Try each of these **temporarily** (on a
throwaway branch), building after each change:

1. **From git**, pinned to a tag: point `deunicode` at its GitHub repository.
2. **From a local path**: clone `deunicode` next to your project, depend on it
   by `path`, and add a `println!` to its code to prove that your build uses
   your copy.
3. **Patch**: go back to the crates.io requirement, but add a `[patch.crates-io]`
   section in the *workspace* `Cargo.toml` that redirects `deunicode` to your
   local clone.

- [ ] you know when to use each one, and why only registry dependencies can be published

<details class="hint">
<summary>Hint 1 — syntax</summary>

```toml
deunicode = { git = "https://github.com/kornelski/deunicode", tag = "v1.6.2" }
deunicode = { path = "../../../deunicode" }

[patch.crates-io]
deunicode = { path = "../deunicode" }
```

Check the repository's tags first: `git ls-remote --tags <url>`.

</details>

<details class="solution">
<summary>Solution: when to use what</summary>

| Source | Use it when | Publishable? |
|--------|-------------|--------------|
| registry (`"1.6"`) | the normal case | ✅ |
| `git` + `tag`/`rev` | you need an unreleased fix, or the crate isn't published | ❌ crates.io rejects git dependencies |
| `path` | crates in the same workspace; local experiments | only together with a `version` (stage 10) |
| `[patch]` | testing a fix to a dependency *of a dependency* without forking the chain | the patch only applies to your workspace |

When you're done: `git switch main && git branch -D <throwaway-branch>`.

</details>

## Task 5.5 — Audit your dependency tree (optional but recommended)

Install and run the two standard supply-chain tools:

```sh
cargo install --locked cargo-audit cargo-deny
cargo audit                 # known vulnerabilities (RustSec advisory database)
cargo deny init && cargo deny check licenses
```

- [ ] you know where to find the license of every crate you ship

## Check your work

<div class="checkpoint">

```sh
shipwright-verify rust 5
```

</div>

## Going further

- `cargo tree -d` lists duplicate versions of the same crate, a common source of
  bloat.
- `cargo update --dry-run` shows what `cargo update` would change.
- Read about [features](https://doc.rust-lang.org/cargo/reference/features.html):
  could transliteration be an *optional* feature of your library, enabled by
  default? What would `default-features = false` users get?

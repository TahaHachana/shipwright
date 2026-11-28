# Stage 3 — The library

<div class="stage-goal">

**Goal:** a documented library crate implementing the
[`slug` spec](../spec/slug.md) for ASCII text, with a small, hard-to-misuse
public API.

**Why it matters:** once people depend on your library, every public name and
signature is a promise ([SemVer](../common/semver-and-changelogs.md)). A good open
source API is small, documented and keeps its invariants out of the user's way.

</div>

Work in `crates/slug/src/lib.rs`. Delete the `add` function that `cargo new`
generated. Transliteration of non-ASCII text comes in stage 5. For now, treat
every non-ASCII character like punctuation, as the spec says.

## Task 3.1 — Design the public API

The checker and your future users rely on this exact API:

```rust,ignore
pub fn slugify(text: &str) -> String;
pub fn slugify_with(text: &str, options: &Options) -> String;

pub struct Options { /* private fields */ }

impl Options {
    pub fn new() -> Self;                                    // the defaults
    pub fn separator(self, c: char) -> Result<Self, InvalidSeparator>;
    pub fn max_len(self, n: usize) -> Self;
    pub fn keep_case(self, yes: bool) -> Self;
}
impl Default for Options { /* same as new() */ }

pub struct InvalidSeparator(/* private */);
```

Usage looks like this:

```rust,ignore
let options = Options::new().separator('_')?.max_len(20);
let s = slugify_with("Hello big world", &options);
```

Create `Options` with its `Default` and builder methods.

- [ ] `Options` fields are **private**
- [ ] invalid separators are impossible to construct

<details class="hint">
<summary>Hint 1 — why private fields?</summary>

With public fields, anyone could write `Options { separator: 'x', .. }` and skip
validation. You could also never add a field without breaking every user who
builds the struct literally. Private fields plus methods let you keep the
invariant *and* evolve the type.

</details>

<details class="hint">
<summary>Hint 2 — builder methods that consume `self`</summary>

`fn max_len(mut self, max_len: usize) -> Self { self.max_len = Some(max_len); self }`
allows chaining. The separator method returns `Result<Self, InvalidSeparator>`
so the `?` operator fits in the chain. `char::is_ascii_punctuation` does the
check.

</details>

## Task 3.2 — A proper error type

`InvalidSeparator` should behave like a good Rust error:

- [ ] it implements `Debug`, `Display` (a helpful message naming the bad
      character) and `std::error::Error`
- [ ] it exposes the rejected character through a method

<details class="hint">
<summary>Hint 1</summary>

Implementing `std::error::Error` lets users put your error in a
`Box<dyn Error>` or an `anyhow::Error`, and use `?` with it. It only requires
`Debug + Display`. A tuple struct with a private field keeps the representation
yours to change.

</details>

## Task 3.3 — Implement the algorithm

Implement `slugify_with` following the spec (steps 2–5), and `slugify` on top of
it.

- [ ] `slugify("  --Hello, World!--  ")` is `"hello-world"`
- [ ] `max_len` cuts at word boundaries and never leaves a trailing separator

<details class="hint">
<summary>Hint 1 — one pass</summary>

Walk the characters once, pushing ASCII alphanumerics into a `String`. When you
see anything else, don't push a separator immediately: remember that one is
*pending*, and push it before the next alphanumeric, unless the output is
still empty. This handles runs, the start and the end in one go.

</details>

<details class="hint">
<summary>Hint 2 — truncation</summary>

Put it in a private helper `fn truncate(slug: &str, max_len: usize, sep: char) -> &str`.
Since the slug is pure ASCII, byte indices are character boundaries, so slicing
`&slug[..max_len]` is safe. Three cases: it already fits; the character right
after the cut is a separator; otherwise go back to the last separator in the cut
part (`rfind`), if any.

</details>

## Task 3.4 — Document everything

Add `#![deny(missing_docs)]` at the top of `lib.rs`, then write doc comments:
a crate-level `//!` overview with an example, and `///` on every public item.
Document **errors** in an `# Errors` section, as the
[API guidelines](https://rust-lang.github.io/api-guidelines/documentation.html)
recommend.

- [ ] `cargo build` passes with `deny(missing_docs)`
- [ ] `cargo doc --open` shows a useful front page

<details class="hint">
<summary>Hint 1</summary>

Examples in doc comments are real code: `cargo test` compiles and runs them
(more in stage 4). Use `?` in an example by ending it with a hidden line,
`# Ok::<(), slug::InvalidSeparator>(())`. Lines starting with `# ` run, but
don't appear in the rendered docs.

</details>

<details class="solution">
<summary>Solution for tasks 3.1–3.4: <code>crates/slug/src/lib.rs</code></summary>

```rust,ignore
{{#include ../../solutions/rust/03-library/crates/slug/src/lib.rs}}
```

A few choices worth noticing:

- `#[derive(Debug, Clone, PartialEq, Eq)]` on public types. The
  [API guidelines](https://rust-lang.github.io/api-guidelines/interoperability.html#types-eagerly-implement-common-traits-c-common-traits)
  ask you to implement common traits eagerly, because users can't add them later.
- `String::with_capacity(text.len())` avoids reallocations: the slug is never
  longer than the input.
- `truncate` returns a `&str` slice and only the caller allocates.

Commit: `git commit -am "Implement slugify for ASCII text"`.

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify rust 3
```

The checker builds a small program against *your* library and runs every ASCII
case from the [spec vectors](../spec/slug.md#test-vectors) through it.

</div>

## Going further

- Read the [Rust API Guidelines checklist](https://rust-lang.github.io/api-guidelines/checklist.html)
  and see how many items `slug` already satisfies.
- Should `Options` be `#[non_exhaustive]`? (It has private fields, so it already
  is, in effect. Why?)
- Could `slugify_with` take `impl AsRef<str>`? What would it cost in API
  clarity?

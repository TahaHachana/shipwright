# Stage 4 — Unit tests

<div class="stage-goal">

**Goal:** a test suite with unit tests for the internals, integration tests that
run the shared spec vectors against the public API, and doc tests that keep the
examples honest.

**Why it matters:** tests are how you accept a stranger's pull request with
confidence, and how you refactor years later without fear. In open source they
also document what the code is *supposed* to do.

</div>

Rust has three kinds of tests built into `cargo test`:

| Kind | Lives in | Sees | Good for |
|------|----------|------|----------|
| **Unit tests** | a `#[cfg(test)] mod tests` inside the source file | private items too | internals, edge cases of helpers |
| **Integration tests** | `tests/*.rs`, one crate per file | only the public API, like a user | behaviour of the public API |
| **Doc tests** | code blocks in `///` and `//!` comments | only the public API | keeping examples correct |

## Task 4.1 — Unit tests

At the bottom of `lib.rs`, add a test module with unit tests for:

- the default separator,
- accepted and rejected separators (check the error's character and message),
- the private `truncate` helper, table-driven: a list of
  `(input, max_len, expected)` tuples in a loop.

- [ ] `cargo test -p slug` runs your unit tests and they pass

<details class="hint">
<summary>Hint 1</summary>

```rust,ignore
#[cfg(test)]          // only compiled for `cargo test`
mod tests {
    use super::*;     // brings private items like `truncate` into scope

    #[test]
    fn default_separator_is_dash() {
        assert_eq!(slugify("a b"), "a-b");
    }
}
```

</details>

<details class="hint">
<summary>Hint 2 — table-driven tests</summary>

Give `assert_eq!` a third argument, a message with the inputs, so that a
failure tells you *which* row failed:
`assert_eq!(truncate(s, n, '-'), want, "truncate({s:?}, {n})")`.

</details>

<details class="solution">
<summary>Solution</summary>

Appended to `crates/slug/src/lib.rs`:

```rust,ignore
{{#include ../../solutions/rust/04-unit-tests/crates/slug/src/lib.rs:158:}}
```

Note `non_ascii_letters_act_as_separators`: it records *current* behaviour on
purpose. In stage 5 this test will fail, and you'll update it. A test that
changes along with a deliberate behaviour change is working as intended.

</details>

## Task 4.2 — Test-only dependencies

The spec vectors are JSON. Reading them needs `serde` and `serde_json`, but
**only in tests**. Your library's users must not pay for them.

- [ ] `serde` (with the `derive` feature) and `serde_json` are listed under
      `[dev-dependencies]` of the library crate, not `[dependencies]`

<details class="hint">
<summary>Hint 1</summary>

`cargo add` has a `--dev` flag and `-p` to choose the package in a workspace, and
`--features` to enable features.

</details>

<details class="solution">
<summary>Solution</summary>

```sh
cargo add -p slug --dev serde --features derive
cargo add -p slug --dev serde_json
```

```toml
{{#include ../../solutions/rust/04-unit-tests/crates/slug/Cargo.toml}}
```

</details>

## Task 4.3 — Run the spec vectors as an integration test

Download the [spec vectors](../spec/slug.md#test-vectors) to
`crates/slug/tests/data/vectors.json` (unchanged!) and write
`crates/slug/tests/vectors.rs` that:

- deserializes the file,
- runs every case **without** `"unicode": true` through `slugify_with`,
- reports **all** failing cases at once, not just the first,
- checks that every entry in `invalid_separators` is rejected.

- [ ] `cargo test -p slug --test vectors` passes

<details class="hint">
<summary>Hint 1 — getting the file</summary>

```sh
mkdir -p crates/slug/tests/data
curl -fsSL -o crates/slug/tests/data/vectors.json \
  https://raw.githubusercontent.com/TahaHachana/shipwright/main/src/spec/vectors.json
```

</details>

<details class="hint">
<summary>Hint 2 — loading it</summary>

`include_str!("data/vectors.json")` embeds the file at compile time, with a
path relative to the test file. Then there's no working-directory confusion at
runtime. Model the JSON with `#[derive(Deserialize)]` structs; `#[serde(default)]`
handles the optional fields.

</details>

<details class="hint">
<summary>Hint 3 — reporting every failure</summary>

Push a message for each mismatch into a `Vec<String>`, then finish with
`assert!(failures.is_empty(), "\n{}", failures.join("\n"))`.

</details>

<details class="solution">
<summary>Solution</summary>

`crates/slug/tests/vectors.rs`:

```rust,ignore
{{#include ../../solutions/rust/04-unit-tests/crates/slug/tests/vectors.rs}}
```

Integration tests can only `use slug::…`, exactly like a user. If a test needs
a private item, it belongs in a unit test instead.

</details>

## Task 4.4 — Doc tests

Make sure your doc comments contain runnable examples: at least the crate-level
example and one on `Options`. Run them on their own:

- [ ] `cargo test -p slug --doc` runs at least one test, and all pass

<details class="hint">
<summary>Hint 1</summary>

If you followed stage 3 you probably have them already. Break one on purpose
(change an expected string) to see a doc test fail, then fix it.

</details>

## Check your work

<div class="checkpoint">

```sh
cargo test --workspace
git add -A && git commit -m "Add unit, integration and doc tests"
shipwright-verify rust 4
```

</div>

## Going further

- Measure coverage with [`cargo llvm-cov`](https://github.com/taiki-e/cargo-llvm-cov).
  Is `truncate` fully covered?
- Property-based testing: with [`proptest`](https://proptest-rs.github.io/proptest/),
  assert invariants for *random* inputs. For example, the output only contains
  `[a-z0-9-]`, never starts or ends with `-`, and `slugify(slugify(x)) == slugify(x)`.
- Try [`cargo nextest`](https://nexte.st), a faster test runner popular in CI.

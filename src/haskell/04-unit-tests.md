# Stage 4 — Tests

<div class="stage-goal">

**Goal:** a test suite with unit tests, QuickCheck properties, the shared spec
vectors, and doctests that keep the `>>>` examples in your Haddock comments
honest.

**Why it matters:** tests are how you accept a stranger's pull request with
confidence, and how you refactor years later without fear. Haskell's type
system catches a lot, but not a wrong slug.

</div>

In cabal, tests are components too: `test-suite` stanzas with their own
`build-depends`, built with `--enable-tests` and run by `cabal test`. This
stage adds two:

| Suite | Framework | Tests |
|-------|-----------|-------|
| `slug-test` | [hspec](https://hspec.github.io) and [QuickCheck](https://hackage.haskell.org/package/QuickCheck) | unit tests, properties, the spec vectors |
| `doctests` | [doctest-parallel](https://hackage.haskell.org/package/doctest-parallel) | the `>>>` examples in the library's Haddock comments |

## Task 4.1 — An hspec test suite

Add a `test-suite slug-test` stanza, with test files in `test/`. Use
`hspec-discover`, so that every `*Spec.hs` module is found and run without a
hand-written list. Test-only packages go in the test suite's `build-depends`,
**never** in the library's: your users would download them for nothing.

- [ ] `cabal test` runs an empty suite successfully

<details class="hint">
<summary>Hint 1 — hspec-discover</summary>

`test/Spec.hs` is one line: `{-# OPTIONS_GHC -F -pgmF hspec-discover #-}`. GHC
then runs the `hspec-discover` program on it, which generates a `main` that
calls the `spec` of every `*Spec` module. The test suite needs the program,
not a library: that's what `build-tool-depends` is for. Each spec module must
also be listed in `other-modules`.

</details>

## Task 4.2 — Unit tests and properties

In `test/Text/SlugSpec.hs`, test `slugify` and `mkSeparator`: accepted and
rejected separators, and the error's character and message. Add a test that
records the *current* behaviour for non-ASCII letters (`Crème` → `cr-me`): it
will change in stage 5.

Then let QuickCheck generate random inputs and check what must hold for **every**
text:

- the slug only contains lowercase ASCII letters, digits and dashes,
- it never starts or ends with a dash, or has two in a row,
- slugifying a slug changes nothing,
- with a maximum length *n*, the slug is at most *n* characters long.

In `test/Text/Slug/InternalSpec.hs`, test `truncateSlug` with a table of cases.

- [ ] `cabal test` runs your tests and properties, and they pass

<details class="hint">
<summary>Hint 1 — hspec in brief</summary>

```haskell
spec :: Spec
spec = describe "slugify" $ do
  it "joins words with a dash" $
    slugify "a b" `shouldBe` "a-b"
  it "is idempotent" $
    property $ \s -> slugify (slugify (T.pack s)) === slugify (T.pack s)
```

`property` comes from QuickCheck. It generates 100 random `String`s, including
plenty of non-ASCII ones. When one fails, QuickCheck *shrinks* it to a minimal
example before reporting it.

</details>

<details class="hint">
<summary>Hint 2 — table-driven tests</summary>

`forM_` over a list of `(input, n, expected)` tuples, with one `it` per row whose
description includes the inputs. hspec reports each row on its own.

</details>

## Task 4.3 — The spec vectors

Download the [spec vectors](../spec/slug.md#test-vectors) to
`test/data/vectors.json` (unchanged!) and write `test/VectorsSpec.hs`, which
decodes them with [aeson](https://hackage.haskell.org/package/aeson) and turns
each case **without** `"unicode": true` into its own test. Check that every
entry in `invalid_separators` is rejected too.

- [ ] every ASCII case shows up as a passing test in `cabal test`'s output

<details class="hint">
<summary>Hint 1 — getting the file</summary>

```sh
mkdir -p test/data
curl -fsSL -o test/data/vectors.json \
  https://raw.githubusercontent.com/TahaHachana/shipwright/main/src/spec/vectors.json
```

cabal runs test suites from the package's directory, so the test can open
`test/data/vectors.json` with a relative path.

</details>

<details class="hint">
<summary>Hint 2 — decoding</summary>

Write `FromJSON` instances by hand with `withObject`, `.:` for required fields
and `.:?` with `.!= default` for optional ones. Turn the `options` object
straight into your library's `Options` while decoding, with `mkSeparator` for the
separator. Watch out: aeson also exports names called `Options` and
`defaultOptions`. Import only what you use from `Data.Aeson`.

</details>

<details class="hint">
<summary>Hint 3 — one test per vector</summary>

`runIO` runs an `IO` action while hspec *builds* the spec tree, so you can load
the file first and then create one `it` per case. A failure names the case.

</details>

<details class="solution">
<summary>Solution for tasks 4.1–4.3</summary>

The new stanza in `slug.cabal`:

```text
{{#include ../../solutions/haskell/04-unit-tests/slug.cabal:39:58}}
```

`test/Spec.hs`:

```haskell
{{#include ../../solutions/haskell/04-unit-tests/test/Spec.hs}}
```

`test/Text/SlugSpec.hs`:

```haskell
{{#include ../../solutions/haskell/04-unit-tests/test/Text/SlugSpec.hs}}
```

`test/Text/Slug/InternalSpec.hs`:

```haskell
{{#include ../../solutions/haskell/04-unit-tests/test/Text/Slug/InternalSpec.hs}}
```

`test/VectorsSpec.hs`:

```haskell
{{#include ../../solutions/haskell/04-unit-tests/test/VectorsSpec.hs}}
```

</details>

## Task 4.4 — Doctests

The `>>>` examples in your Haddock comments are code, and code that isn't run
goes stale. Add a second test suite, `doctests`, that runs them with
[doctest-parallel](https://hackage.haskell.org/package/doctest-parallel).

- [ ] `cabal test doctests` reports `Examples: 8  Tried: 8  Errors: 0` (your count may differ)
- [ ] changing an expected result in a comment makes it fail

<details class="hint">
<summary>Hint 1 — setup</summary>

The suite's `main` is `mainFromCabal "slug" =<< getArgs`. doctest-parallel runs
the examples through GHC's interpreter, which has to find your library's
dependencies. cabal tells it where they are in an *environment file*, but only
if `cabal.project` asks for one: `write-ghc-environment-files: always`. Ignore
the `.ghc.environment.*` files it writes in git.

</details>

<details class="hint">
<summary>Hint 2 — "Could not find module Text.Slug"</summary>

cabal writes the environment file at the *end* of a command. On a fresh clone,
`cabal test` builds everything and runs the doctests *before* that, so they
fail once. Build first: `cabal build all --enable-tests`, then `cabal test all`.
CI does the same in [stage 9](09-ci.md).

</details>

<details class="hint">
<summary>Hint 3 — OverloadedStrings in examples</summary>

`slugify "Hello"` needs `OverloadedStrings` to make `"Hello"` a `Text`. Examples
don't see the module's `LANGUAGE` pragmas: put `>>> :set -XOverloadedStrings` in
a `-- $setup` block in each module that needs it.

</details>

<details class="solution">
<summary>Solution</summary>

The stanza in `slug.cabal`:

```text
{{#include ../../solutions/haskell/04-unit-tests/slug.cabal:60:}}
```

`doctests/Main.hs`:

```haskell
{{#include ../../solutions/haskell/04-unit-tests/doctests/Main.hs}}
```

`cabal.project`:

```text
{{#include ../../solutions/haskell/04-unit-tests/cabal.project}}
```

`.gitignore`:

```gitignore
{{#include ../../solutions/haskell/04-unit-tests/.gitignore}}
```

</details>

## Check your work

<div class="checkpoint">

```sh
cabal build all --enable-tests && cabal test all
git add -A && git commit -m "Add unit tests, properties and doctests"
shipwright-verify haskell 4
```

</div>

## Going further

- Measure coverage: `cabal test --enable-coverage` writes an HTML report with
  [hpc](https://hackage.haskell.org/package/hpc). Is `truncateSlug` fully
  covered?
- Compare hspec with [tasty](https://hackage.haskell.org/package/tasty), which
  combines hspec, QuickCheck, HUnit and golden tests in one runner.
- Write a custom QuickCheck generator that produces *realistic* titles (words,
  spaces, punctuation) instead of random characters, and see whether the
  properties still find edge cases.

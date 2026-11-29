# Stage 3 — The library

<div class="stage-goal">

**Goal:** a documented library implementing the [`slug` spec](../spec/slug.md)
for ASCII text, with a small API that makes invalid options impossible to
build.

**Why it matters:** once people depend on your library, every exported name and
type is a promise (the [PVP](https://pvp.haskell.org) decides which changes
break it). Haskell gives you strong tools to keep that promise small: export
lists, abstract types and smart constructors.

</div>

Transliteration of non-ASCII text comes in stage 5. For now, treat every
non-ASCII character like punctuation, as the spec says.

## Task 3.1 — Design the public API

The checker and your future users rely on this API, in module `Text.Slug`:

```haskell
slugify      :: Text -> Text                  -- default options
slugifyWith  :: Options -> Text -> Text

data Options                                  -- abstract: constructor not exported
defaultOptions :: Options
setSeparator   :: Separator -> Options -> Options
setMaxLength   :: Natural -> Options -> Options
setKeepCase    :: Bool -> Options -> Options

data Separator                                -- abstract
mkSeparator   :: Char -> Either InvalidSeparator Separator
separatorChar :: Separator -> Char

data InvalidSeparator                         -- an Exception
rejectedSeparator :: InvalidSeparator -> Char
```

Usage looks like this:

```haskell
case mkSeparator '_' of
  Left err -> ...
  Right sep -> slugifyWith (setMaxLength 20 (setSeparator sep defaultOptions)) "Hello big world"
```

- [ ] `Options` and `Separator` are exported **without** their constructors
- [ ] there's no way to build options with an invalid separator

<details class="hint">
<summary>Hint 1 — why a Separator type?</summary>

Compare `setSeparator :: Char -> Options -> Either InvalidSeparator Options`. It
works, but every option change that *might* involve a separator returns an
`Either`, and code that already checked the character has to check it again.
With a `Separator` type, the check happens once, in `mkSeparator`, and the type
carries the proof: a function that takes a `Separator` can't get a bad one.
This idea is often called
["parse, don't validate"](https://lexi-lambda.github.io/blog/2019/11/05/parse-don-t-validate/).

</details>

<details class="hint">
<summary>Hint 2 — hiding constructors</summary>

An export list names what a module exports. `Options(..)` exports the type and
its constructors; `Options` alone exports only the type. Users then can't
pattern match on it or build one with record syntax. That also means you can
add a field later without breaking them.

</details>

<details class="hint">
<summary>Hint 3 — the argument order</summary>

Haskell functions take the "configuration" first and the data last
(`slugifyWith options text`, `setMaxLength n options`), so they compose:
`map (slugifyWith options) titles`, or
`setKeepCase True . setMaxLength 20 $ defaultOptions`.

</details>

## Task 3.2 — Implement the algorithm

Implement steps 2–5 of the spec with [`Data.Text`](https://hackage.haskell.org/package/text/docs/Data-Text.html).
Add `text` to the library's `build-depends`. Put the truncation helper in a
separate module, `Text.Slug.Internal`, so the tests in stage 4 can reach it.

- [ ] `slugify "  --Hello, World!--  "` is `"hello-world"`
- [ ] `slugifyWith (setMaxLength 8 defaultOptions) "hello world"` is `"hello"`

<details class="hint">
<summary>Hint 1 — a pipeline</summary>

`T.split (not . isWordChar)` cuts the text at every non-word character and
leaves empty pieces where several were in a row. Drop those
(`filter (not . T.null)`), and `T.intercalate` the rest. No separator can end up
at the start, at the end, or twice in a row.

</details>

<details class="hint">
<summary>Hint 2 — Data.Char is about Unicode</summary>

`isAlphaNum 'é'` is `True`, so use `isAsciiLower`, `isAsciiUpper` and `isDigit`
for words. For separators, `isPunctuation '$'` is `False`: Unicode calls
``$+<=>^`|~`` *symbols*. ASCII punctuation is `isAscii c && (isPunctuation c || isSymbol c)`.
And lowercase *after* splitting: `toLower` turns the Kelvin sign `K` (U+212A)
into an ASCII `k`.

</details>

<details class="hint">
<summary>Hint 3 — truncation</summary>

`T.take n slug` gives the cut. If the character right after the cut is a
separator, you cut at a word boundary. Otherwise `T.breakOnEnd sep cut` splits
after the last separator in the cut: keep what's before it, or the whole cut if
there's no separator (a single long word).

</details>

<details class="hint">
<summary>Hint 4 — Internal modules</summary>

Exposing a `.Internal` module is a common Haskell convention: it's there for
tests and power users, with a clear warning that it may change in any release.
List it in `exposed-modules` next to `Text.Slug`.

</details>

## Task 3.3 — A proper error

`InvalidSeparator` should behave like a good Haskell error type:

- [ ] it has `Eq` and `Show` instances
- [ ] it's an instance of `Exception`, with a readable `displayException`
      naming the bad character

<details class="hint">
<summary>Hint 1</summary>

`Either` is the normal way to report an expected failure, but an `Exception`
instance costs nothing and lets users `throwIO` it in `IO` code. `show` is for
programmers (it should look like Haskell code), `displayException` is for
humans.

</details>

## Task 3.4 — Document everything

Write Haddock comments: a module header with a description and an example, and a
`-- |` comment on every export. Examples use `>>>` followed by the expected
result. They show up nicely in the docs, and in stage 4 they become tests.

- [ ] `cabal haddock lib:slug` reports 100% coverage for both modules

<details class="hint">
<summary>Hint 1</summary>

Haddock prints a coverage report: `100% ( 16 / 16) in 'Text.Slug'`. Anything
below 100% lists the undocumented names. Section headings in the export list
(`-- * Options`) structure the generated page. `cabal haddock --open` opens it.
From a container, open `dist-newstyle/.../index.html` from the host instead.

</details>

<details class="solution">
<summary>Solution for tasks 3.1–3.4</summary>

`src/Text/Slug.hs`:

```haskell
{{#include ../../solutions/haskell/03-library/src/Text/Slug.hs}}
```

`src/Text/Slug/Internal.hs`:

```haskell
{{#include ../../solutions/haskell/03-library/src/Text/Slug/Internal.hs}}
```

The library's stanza in `slug.cabal`:

```text
{{#include ../../solutions/haskell/03-library/slug.cabal:15:26}}
```

A few choices worth noticing:

- The fields of `Options` are strict (`!`), so a chain of `set…` calls doesn't
  build up unevaluated thunks.
- `Natural` (from `base`) makes a negative maximum length a type error.
- The `-- $setup` block isn't documentation: it's setup code for the examples,
  used by the doctests in stage 4.
- The executable is now a placeholder that prints a slug. The real CLI comes in
  stage 6.

Commit: `git add -A && git commit -m "Implement slugify for ASCII text"`.

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify haskell 3
```

The checker runs a small program against *your* library, inside your project,
with every ASCII case from the [spec vectors](../spec/slug.md#test-vectors).

</div>

## Going further

- Should `Options` have an `IsString` or `Semigroup` instance? What would each
  promise, and could you take it back later?
- Read the [PVP](https://pvp.haskell.org) and list which changes to `Text.Slug`
  would need a major version bump. (Adding an export can break users who import
  the module without an import list.)
- Look at how [`text`](https://hackage.haskell.org/package/text) itself splits its
  API into stable modules and `.Internal` ones.

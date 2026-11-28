# Stage 3 — The library

<div class="stage-goal">

**Goal:** a documented library implementing the [`slug` spec](../spec/slug.md)
for ASCII text, with an idiomatic F# API whose public surface is declared in a
signature file, and that C# developers can call too.

**Why it matters:** once people depend on your package, every public name is a
promise ([SemVer](../common/semver-and-changelogs.md)). F# gives you an unusually
precise tool for controlling exactly what's public: the signature file.

</div>

Transliteration comes in stage 5. For now, treat every non-ASCII character like
punctuation, as the spec says.

## Task 3.1 — Design the API

Validation errors are values in F#, not exceptions. The checker and your users
rely on this API, all inside a top-level module `Slug`:

```fsharp
type SlugError =
    | InvalidSeparator of separator: char
    | NegativeMaxLength of maxLength: int

type Options // opaque: read-only properties Separator, MaxLength, KeepCase

module Options =
    val defaults: Options
    val withSeparator: separator: char -> options: Options -> Result<Options, SlugError>
    val withMaxLength: maxLength: int -> options: Options -> Result<Options, SlugError>
    val withKeepCase: keepCase: bool -> options: Options -> Options

val slugify: text: string -> string
val slugifyWith: options: Options -> text: string -> string
```

```fsharp
Slug.Options.defaults
|> Slug.Options.withSeparator '_'
|> Result.bind (Slug.Options.withMaxLength 9)
|> Result.map (fun options -> Slug.slugifyWith options "one two three")
// Ok "one_two"
```

- [ ] an invalid `Options` value can't be constructed by users

<details class="hint">
<summary>Hint 1 — why not a public record?</summary>

`{ Separator = 'x'; MaxLength = None; KeepCase = false }` would skip validation,
and every new field would break every caller who builds one. A type that users
can only obtain through `Options.defaults` and the `with…` functions is always
valid, and can grow. A class with an `internal` constructor does it.

</details>

<details class="hint">
<summary>Hint 2 — a type and a module with the same name</summary>

F# lets a module share a name with a type (`Options` the type, `Options` the
module of functions about it). The compiler adds a `Module` suffix to the
module's compiled name. Mark the module `[<RequireQualifiedAccess>]` so callers
always write `Options.defaults`.

</details>

## Task 3.2 — A signature file

Put the public API in `src/Slug/Slug.fsi`, with `///` doc comments, and the
implementation in `Slug.fs`. Add `Slug.fsi` **before** `Slug.fs` in the project.

- [ ] anything not in `Slug.fsi` is invisible outside the library

<details class="hint">
<summary>Hint 1</summary>

A signature file is like a header: the compiler checks that `Slug.fs` matches it
exactly, and hides everything else, even top-level `let`s without `private`. To
expose a helper to the test project only (stage 4), declare it
`val internal truncate: …` in the signature.

</details>

## Task 3.3 — Implement the algorithm

Implement `slugifyWith` following the spec (steps 2–5), with a `truncate`
helper, and `slugify` on top of it.

- [ ] `Slug.slugify "  --Hello, World!--  "` is `"hello-world"`

<details class="hint">
<summary>Hint 1 — a regex finds the words</summary>

`Regex("[A-Za-z0-9]+").Matches text` returns exactly the spec's words, and
`String.Join(separator, words)` handles runs and both ends. Don't use `\w`: in
.NET it matches Unicode letters and `_`.

</details>

<details class="hint">
<summary>Hint 2 — punctuation</summary>

`Char.IsPunctuation` isn't the spec's set: it rejects `+`, `$`, `^` (they're
"symbols" in Unicode) and accepts non-ASCII punctuation. Spell out the 32 ASCII
punctuation characters.

</details>

## Task 3.4 — Friendly to C#

C# developers will see your module as a static class. F# names like `slugify`
look odd there. Give the two main functions C#-style compiled names, then check
the result.

- [ ] from C#, `Slug.Slugify("Hello")` compiles

<details class="hint">
<summary>Hint 1</summary>

`[<CompiledName("Slugify")>]` on the `let` (and in the signature) changes the
.NET name without changing the F# one. To try it, create a throwaway C# console
project (`dotnet new console -n CSharpDemo`, which is C# by default), add a reference
to your library, and call it.

</details>

<details class="solution">
<summary>Solution for tasks 3.1–3.4</summary>

`src/Slug/Slug.fsi`:

```fsharp
{{#include ../../solutions/fsharp/03-library/src/Slug/Slug.fsi}}
```

`src/Slug/Slug.fs`:

```fsharp
{{#include ../../solutions/fsharp/03-library/src/Slug/Slug.fs}}
```

```sh
dotnet build
git add -A && git commit -m "Implement slugify for ASCII text"
```

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify fsharp 3
```

The checker builds a small program against *your* library and runs every ASCII
case from the [spec vectors](../spec/slug.md#test-vectors) through it.

</div>

## Going further

- Read the [F# component design guidelines](https://learn.microsoft.com/dotnet/fsharp/style-guide/component-design-guidelines),
  especially the parts about libraries meant for other .NET languages.
- C# callers would find `Result` awkward. How would you add a C#-friendly
  `TrySlugify(text, separator, out result)` without cluttering the F# API?

# Stage 4 — Tests

<div class="stage-goal">

**Goal:** an xUnit test project with unit tests for the internals (including
the `internal` truncation helper) and data-driven tests that run the shared spec
vectors against the public API.

**Why it matters:** tests are how you accept a stranger's pull request with
confidence. In .NET, the test project is a separate project in the solution,
and `dotnet test` runs it the same way locally and in CI.

</div>

## Task 4.1 — Create the test project

Create an F# xUnit project in `tests/Slug.Tests`, add it to the solution,
reference the library, and update its package versions.

- [ ] `dotnet test` runs (with zero or more tests)

<details class="hint">
<summary>Hint 1 — templates go stale</summary>

`dotnet new xunit -lang F#` pins the package versions that were current when your
SDK was built. Check each one on [nuget.org](https://www.nuget.org) (or with
`dotnet list package --outdated`) and update.

</details>

## Task 4.2 — Unit tests

Test the default separator, accepted and rejected separators, the negative
maximum length, and `truncate`. To test `truncate`, which is `internal`, let the
test assembly see internals.

- [ ] `dotnet test` passes

<details class="hint">
<summary>Hint 1 — Fact and Theory</summary>

`[<Fact>]` is one test. `[<Theory>]` with several `[<InlineData(...)>]` runs the
same test for each row. F# allows ``` ``double-backtick names`` ```, which read
like sentences in the test output.

</details>

<details class="hint">
<summary>Hint 2 — InternalsVisibleTo</summary>

In `Slug.fsproj`: `<InternalsVisibleTo Include="Slug.Tests" />`. The SDK turns it
into the assembly attribute.

</details>

<details class="solution">
<summary>Solution</summary>

`tests/Slug.Tests/SlugTests.fs`:

```fsharp
{{#include ../../solutions/fsharp/04-unit-tests/tests/Slug.Tests/SlugTests.fs}}
```

The "non-ASCII letters act as separators" test documents *current* behaviour.
It will fail in stage 5, and you'll update it.

</details>

## Task 4.3 — The spec vectors

Download the [spec vectors](../spec/slug.md#test-vectors) to
`tests/Slug.Tests/data/vectors.json` (unchanged!), copy the file next to the test
assembly at build time, and run each non-Unicode case as one row of a
`[<Theory>]`.

- [ ] `dotnet test --logger "console;verbosity=detailed"` lists one result per case, by name

<details class="hint">
<summary>Hint 1 — getting the file there</summary>

`<None Include="data/vectors.json" CopyToOutputDirectory="PreserveNewest" />`
copies it to `bin/…`. Find it with `AppContext.BaseDirectory`, not the current
directory.

</details>

<details class="hint">
<summary>Hint 2 — rows from data</summary>

`[<MemberData(nameof cases)>]` takes rows from a module-level value of type
`obj array seq`. Put the case name first, so it appears in the test name.
`System.Text.Json` is part of .NET: no package needed to read the file.

</details>

<details class="solution">
<summary>Solution</summary>

`tests/Slug.Tests/Slug.Tests.fsproj`:

```xml
{{#include ../../solutions/fsharp/04-unit-tests/tests/Slug.Tests/Slug.Tests.fsproj}}
```

`tests/Slug.Tests/VectorTests.fs`:

```fsharp
{{#include ../../solutions/fsharp/04-unit-tests/tests/Slug.Tests/VectorTests.fs}}
```

The Unicode cases are filtered out of the data rather than skipped inside the
test, so they don't count as passed. xUnit v2 has no way to skip a single row at
runtime.

```sh
dotnet test
git add -A && git commit -m "Add unit tests and spec vectors"
```

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify fsharp 4
```

</div>

## Going further

- [Expecto](https://github.com/haf/expecto) is a popular F#-first test framework
  where tests are plain values. Try rewriting a few tests with it.
- Property-based testing with [FsCheck](https://fscheck.github.io/FsCheck/):
  `slugify (slugify x) = slugify x` for any string.
- Coverage: the template already includes `coverlet.collector`.
  Try `dotnet test --collect:"XPlat Code Coverage"`.

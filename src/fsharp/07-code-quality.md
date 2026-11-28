# Stage 7 — Code quality

<div class="stage-goal">

**Goal:** Fantomas formatting pinned as a local .NET tool, warnings treated as
errors with a few useful extra warnings switched on, and a git hook that checks
both before each commit.

**Why it matters:** consistent formatting ends style debates in review. Treating
warnings as errors stops them from piling up until nobody reads them. Local tools
mean every contributor and CI use the exact same tool versions.

</div>

## Task 7.1 — Fantomas as a local tool

.NET *local tools* are pinned per repository in a tool manifest, and restored
like packages. Install [Fantomas](https://fsprojects.github.io/fantomas/) as one,
then format everything.

- [ ] `dotnet tool restore && dotnet fantomas --check .` passes

<details class="hint">
<summary>Hint 1</summary>

`dotnet new tool-manifest` creates the manifest. In .NET 10 it's
`dotnet-tools.json` at the repository root (older SDKs used `.config/`). Then
`dotnet tool install fantomas` adds and pins it. Contributors run
`dotnet tool restore` once. Fantomas reads its settings from `.editorconfig`.

</details>

<details class="hint">
<summary>Hint 2 — exit codes</summary>

`dotnet fantomas --check .` exits with 2 when files need formatting, which is
not a crash. `dotnet fantomas .` formats them.

</details>

<details class="solution">
<summary>Solution</summary>

```sh
dotnet new tool-manifest
dotnet tool install fantomas
dotnet fantomas .
```

`dotnet-tools.json`:

```json
{{#include ../../solutions/fsharp/07-code-quality/dotnet-tools.json}}
```

</details>

## Task 7.2 — Warnings as errors

In `Directory.Build.props`, make every warning an error and switch on two
opt-in warnings: **1182** (unused variables) and **3390** (malformed XML doc
comments).

- [ ] `dotnet build` passes
- [ ] adding `let unused = 1` inside a function breaks the build

<details class="solution">
<summary>Solution</summary>

Added to `Directory.Build.props`:

```xml
  <PropertyGroup Label="Code quality">
    <TreatWarningsAsErrors>true</TreatWarningsAsErrors>
    <!-- Opt-in warnings: 1182 = unused variables, 3390 = malformed XML doc comments. -->
    <WarnOn>$(WarnOn);1182;3390</WarnOn>
  </PropertyGroup>
```

</details>

## Task 7.3 — A pre-commit hook everyone can use

Store a `pre-commit` hook in a committed `.githooks/` directory that checks
formatting and builds, and point git at it. Add `dotnet tool restore` to the dev
container's `postCreateCommand`.

- [ ] `git config core.hooksPath` prints `.githooks`

<details class="solution">
<summary>Solution</summary>

`.githooks/pre-commit`:

```sh
{{#include ../../solutions/fsharp/07-code-quality/.githooks/pre-commit}}
```

```sh
chmod +x .githooks/pre-commit
git config core.hooksPath .githooks
git add -A && git commit -m "Add Fantomas, warnings as errors and a pre-commit hook"
```

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify fsharp 7
```

</div>

## Going further

- [FSharp.Analyzers](https://github.com/ionide/FSharp.Analyzers.SDK) and
  [FSharpLint](https://fsprojects.github.io/FSharpLint/) add lint rules beyond the
  compiler's warnings.
- F# 9 added [nullable reference types](https://learn.microsoft.com/dotnet/fsharp/language-reference/values/null-values)
  (`<Nullable>enable</Nullable>`). What do they find in the CLI's stdin loop?

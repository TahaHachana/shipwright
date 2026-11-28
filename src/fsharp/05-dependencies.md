# Stage 5 — Using libraries

<div class="stage-goal">

**Goal:** transliterate Unicode with a NuGet package, manage every package version
centrally, lock the resolved versions, choose your **FSharp.Core** floor
deliberately, and pass the **full** spec.

**Why it matters:** every dependency is code your users get. In F#, one
dependency matters more than any other: FSharp.Core, the F# standard library.
Whatever version your library requires becomes the minimum for every project
that uses it.

</div>

## Task 5.1 — Choose a package

Search [nuget.org](https://www.nuget.org) for transliteration libraries and
compare license, maintenance, dependencies and output.

- [ ] you can explain your choice in one sentence (put it in the commit message!)

<details class="hint">
<summary>Hint 1 — the candidates</summary>

| Package | License | Latest | Dependencies |
|---------|---------|--------|--------------|
| [`AnyAscii`](https://www.nuget.org/packages/AnyAscii) | ISC | 0.3.3 (2025) | none |
| [`Unidecode.NET`](https://www.nuget.org/packages/Unidecode.NET) | MIT | 2.2.1 (2025) | none |
| [`UnidecodeSharp`](https://www.nuget.org/packages/UnidecodeSharp) | **none declared** | 1.0.0 (2014) | none |

`UnidecodeSharp` declares no license, so legally you may not use it at all.
The reference solution uses `AnyAscii`, like the Go and Python tracks.

</details>

## Task 5.2 — Central package management and lock files

Before adding anything, set up two .NET practices:

1. **Central package management**: a `Directory.Packages.props` at the root with
   `ManagePackageVersionsCentrally` and one `<PackageVersion>` per package.
   Projects then use `<PackageReference Include="…" />` **without** a version.
2. **Lock files**: `RestorePackagesWithLockFile` in `Directory.Build.props`, so
   every restore writes `packages.lock.json` with exact versions and hashes.

Move the test project's package versions into `Directory.Packages.props`.

- [ ] no `<PackageReference>` in any project has a `Version`
- [ ] `packages.lock.json` exists next to each project, and is committed

## Task 5.3 — FSharp.Core, explicitly

Run `dotnet test` now. The test run fails while loading the tests: *Could not
load file or assembly 'FSharp.Core'*.

The SDK normally adds an **implicit** FSharp.Core reference, at the version that
ships with the SDK. Under central package management that implicit reference
gets no version, and the library is silently not copied to the output. Fix it, and
use the opportunity to choose the version deliberately.

- [ ] `FSharp.Core` has a central version, referenced explicitly by every project
- [ ] the version is a floor you're happy to impose on your users

<details class="hint">
<summary>Hint 1</summary>

`<DisableImplicitFSharpCoreReference>true</DisableImplicitFSharpCoreReference>`
plus `<PackageReference Include="FSharp.Core" />` in `Directory.Build.props`,
and a `<PackageVersion Include="FSharp.Core" Version="…" />`.

</details>

<details class="hint">
<summary>Hint 2 — which version?</summary>

The [FSharp.Core guidance](https://fsharp.github.io/fsharp-compiler-docs/fsharp-core-notes.html)
for libraries: reference the *lowest* version that has what you need, not the
newest. Applications can always use a newer FSharp.Core than a library asks for,
but never an older one. You need nothing recent, so a version from the F# 8
era such as `8.0.400` keeps your package usable by almost everyone. With central
management, your tests run against that same version, so the floor is tested.

</details>

<details class="solution">
<summary>Solution for 5.2 and 5.3</summary>

`Directory.Packages.props`:

```xml
{{#include ../../solutions/fsharp/05-dependencies/Directory.Packages.props}}
```

`Directory.Build.props`:

```xml
{{#include ../../solutions/fsharp/05-dependencies/Directory.Build.props}}
```

</details>

## Task 5.4 — Use AnyAscii

Add `AnyAscii` to the library, transliterate before finding words, update the
test that documented the old behaviour, and stop filtering out the Unicode vectors.

- [ ] `dotnet test` passes **all** vectors

<details class="solution">
<summary>Solution</summary>

`src/Slug/Slug.fsproj` gets `<PackageReference Include="AnyAscii" />`, and in
`Slug.fs`:

```fsharp
open AnyAscii
// ...
let slugifyWith (options: Options) (text: string) =
    let words = word.Matches(text.Transliterate()) |> Seq.map _.Value
```

`Transliterate` is a C# extension method on `string`. F# picks it up after
`open AnyAscii`.

```sh
dotnet test
git add -A
git commit -m "Transliterate non-ASCII text with AnyAscii" \
  -m "AnyAscii is ISC-licensed and has no dependencies."
```

</details>

## Task 5.5 — Dependencies from source

NuGet has **no git dependencies**: a package always comes from a feed. To use
unreleased code you have two options. Try both on a throwaway branch:

1. **Project reference**: clone the dependency next to your repository and
   reference its project file directly (`<ProjectReference Include="../../../anyascii/impl/csharp/…" />`).
2. **Local feed** (stage 10 does this for your own package): `dotnet pack` the
   dependency into a folder and add that folder as a package source.

- [ ] you can explain why a published package can only depend on other packages

## Task 5.6 — Audit

```sh
dotnet list package --vulnerable --include-transitive
dotnet list package --outdated
```

NuGet also checks for known vulnerabilities on every restore (warning NU1901–NU1904).

`--outdated` lists FSharp.Core as outdated: that's your floor, on purpose. Raise it
only when you need something newer, and say so in the changelog.

## Check your work

<div class="checkpoint">

```sh
shipwright-verify fsharp 5
```

</div>

## Going further

- `dotnet restore --locked-mode` fails if a lock file is out of date (CI uses it
  in stage 9).
- Read [central package management](https://learn.microsoft.com/nuget/consume-packages/central-package-management)
  and [lock files](https://learn.microsoft.com/nuget/consume-packages/package-references-in-project-files#locking-dependencies).

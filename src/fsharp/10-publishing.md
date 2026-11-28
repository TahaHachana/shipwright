# Stage 10 — Packaging & publishing

<div class="stage-goal">

**Goal:** both projects packaged for nuget.org (unique IDs, complete metadata,
README, SourceLink and symbols), the CLI packaged as a **.NET tool**, and your
packages installed from a **local feed** by a separate project, exactly as they will
be from nuget.org.

**Why it matters:** a package on nuget.org is permanent: you can *unlist* a version
but never replace it. There's no public test server to practice on, but a folder
is a perfectly valid NuGet feed, so you can rehearse everything locally.

</div>

## Task 10.1 — Package identity and metadata

Give each project a unique **PackageId** (nuget.org IDs are first-come,
first-served: use a prefix you own, like `YourHandle.Slug`), a `Description`,
and shared metadata in `Directory.Build.props`: project and repository URLs,
tags, and the README as the package readme.

- [ ] `dotnet pack` produces `YourHandle.Slug.0.1.0.nupkg` containing `README.md` and `lib/net10.0/Slug.xml`

<details class="hint">
<summary>Hint 1 — the README in the package</summary>

`<PackageReadmeFile>README.md</PackageReadmeFile>` names it, and a
`<None Include="README.md" Pack="true" PackagePath="/" />` item puts it in the
package. Put that item in `Directory.Build.props` with
`$(MSBuildThisFileDirectory)` so every packable project shares it.

</details>

<details class="hint">
<summary>Hint 2 — reserve your prefix</summary>

Once you've published, you can ask nuget.org to
[reserve the ID prefix](https://learn.microsoft.com/nuget/nuget-org/id-prefix-reservation)
`YourHandle.*`. Nobody else can then publish under it, and your packages get a
verified checkmark.

</details>

## Task 10.2 — SourceLink and symbols

Make the packages debuggable: SourceLink records the repository and commit so a
debugger can fetch the exact source, and symbols (`.pdb`) ship in a separate
`.snupkg` that nuget.org serves to debuggers.

- [ ] `dotnet pack` also produces `.snupkg` files
- [ ] the `.nuspec` inside the `.nupkg` has a `<repository … commit="…">` element

<details class="hint">
<summary>Hint 1</summary>

SourceLink for GitHub is built into the .NET 8+ SDK. You only switch on
`PublishRepositoryUrl`, `EmbedUntrackedSources`, `IncludeSymbols` with
`SymbolPackageFormat` `snupkg`, and `ContinuousIntegrationBuild` in CI (for
deterministic paths).

</details>

<details class="solution">
<summary>Solution for 10.1 and 10.2</summary>

`Directory.Build.props`:

```xml
{{#include ../../solutions/fsharp/10-publishing/Directory.Build.props}}
```

`src/Slug/Slug.fsproj`:

```xml
{{#include ../../solutions/fsharp/10-publishing/src/Slug/Slug.fsproj}}
```

```console
$ dotnet pack -c Release -o artifacts
$ unzip -l artifacts/YourHandle.Slug.0.1.0.nupkg
  YourHandle.Slug.nuspec  lib/net10.0/Slug.dll  lib/net10.0/Slug.xml  README.md  ...
$ unzip -p artifacts/YourHandle.Slug.0.1.0.nupkg '*.nuspec' | grep -E 'dependency|repository'
    <repository type="git" url="https://github.com/your-user/slug" commit="72f7a53..." />
    <dependency id="AnyAscii" version="0.3.3" />
    <dependency id="FSharp.Core" version="8.0.400" />
```

The dependencies show the floors from stage 5: NuGet reads `version="8.0.400"` as
"8.0.400 or newer".

</details>

## Task 10.3 — The CLI as a .NET tool

A .NET tool is a NuGet package that `dotnet tool install` turns into a command.
Make the CLI one, with the command name `slug`, then install it from your local
folder.

- [ ] `dotnet tool install --global YourHandle.Slug.Cli --add-source ./artifacts` works, then `slug --version`

<details class="solution">
<summary>Solution</summary>

`src/Slug.Cli/Slug.Cli.fsproj`:

```xml
{{#include ../../solutions/fsharp/10-publishing/src/Slug.Cli/Slug.Cli.fsproj}}
```

```sh
dotnet pack -c Release -o artifacts
dotnet tool install --global YourHandle.Slug.Cli --add-source ./artifacts
slug --version
dotnet tool uninstall --global YourHandle.Slug.Cli
```

The tool package carries its dependencies (AnyAscii, Argu, FSharp.Core) inside,
so installing it never conflicts with anything else.

</details>

## Task 10.4 — Be your own first user

Create a separate project `Consumer` that references `YourHandle.Slug` 0.1.0 **as a
package**, from your local folder feed, and prints slugified permalinks. Configure
the feeds in a `nuget.config` so that **only** your package comes from the local
folder and everything else from nuget.org.

- [ ] `dotnet run` in `Consumer` prints the permalinks

<details class="hint">
<summary>Hint 1 — package source mapping</summary>

`<packageSourceMapping>` assigns package ID patterns to sources. Without it, NuGet
asks every source for every package, which is how "dependency confusion" attacks
work. With it, `YourHandle.*` comes only from your feed.

</details>

<details class="hint">
<summary>Hint 2 — stale packages</summary>

NuGet caches every package it has seen in `~/.nuget/packages`. If you re-pack
0.1.0 after a change, the consumer still gets the cached copy. Delete
`~/.nuget/packages/yourhandle.slug`, or bump the version.

</details>

<details class="solution">
<summary>Solution</summary>

`Consumer.fsproj`:

```xml
{{#include ../../solutions/fsharp/consumer/Consumer.fsproj}}
```

`nuget.config`:

```xml
{{#include ../../solutions/fsharp/consumer/nuget.config}}
```

`Program.fs`:

```fsharp
{{#include ../../solutions/fsharp/consumer/Program.fs}}
```

```console
$ dotnet run
/blog/hello-world
/blog/creme-brulee-a-recipe
/blog/f-10-is-here
```

</details>

## Check your work

<div class="checkpoint">

From your `slug` repository:

```sh
git add -A && git commit -m "Prepare packages for nuget.org"
shipwright-verify fsharp 10
```

</div>

## Going further

- [Package validation](https://learn.microsoft.com/dotnet/fundamentals/apicompat/package-validation/overview)
  (`<EnablePackageValidation>`, with a baseline version once 0.1.0 is published)
  fails the build on accidental breaking API changes.
- Publish to [GitHub Packages](https://docs.github.com/packages/working-with-a-github-packages-registry/working-with-the-nuget-registry)
  as a private feed.

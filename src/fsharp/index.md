# F# track

In this track you build `slug` in F# and ship it: a library on
[nuget.org](https://www.nuget.org) that works from both F# and C#, a CLI
installable as a .NET tool or as a self-contained binary, CI on three operating
systems, and a maintenance routine.

F# lives inside the .NET platform, and that shapes this track. You'll use the same
SDK, project files, package manager and registry as C# developers, and you'll
also meet the questions specific to F# library authors: which FSharp.Core to
depend on, and how the API looks from C#.

## Before you start

You should be comfortable with basic F#: `let` bindings, records and unions,
pattern matching, pipelines, `Result` and `Option`, and modules. If not,
[F# for Fun and Profit](https://fsharpforfunandprofit.com/) or
[the F# docs tour](https://learn.microsoft.com/dotnet/fsharp/tour) are enough.

You need git, a GitHub account, and either a container engine with the dev
container CLI (see [the background chapter](../common/devcontainers.md)) or the
[.NET 10 SDK](https://dot.net) installed natively.

## The ecosystem at a glance

| Concern | .NET / F# tool |
|---------|----------------|
| SDK pin | `global.json` |
| Build, test, pack, publish | the `dotnet` CLI (MSBuild underneath) |
| Projects / solution | `*.fsproj` / `*.slnx` |
| Shared settings | `Directory.Build.props` |
| Package versions / lockfiles | `Directory.Packages.props` (central package management) / `packages.lock.json` |
| Developer tools | local .NET tools (`dotnet-tools.json`) |
| Formatter | [Fantomas](https://fsprojects.github.io/fantomas/) |
| Test framework | [xUnit](https://xunit.net) (alternatives: Expecto, NUnit) |
| API docs | XML doc comments (`///`) |
| Package registry | [nuget.org](https://www.nuget.org) |

## Stages

| # | Stage | You will learn |
|---|-------|----------------|
| 1 | [Isolated dev environment](01-dev-environment.md) | dev containers, `global.json`, SDK feature bands |
| 2 | [Git repository & project layout](02-project-init.md) | solutions, projects, `Directory.Build.props` |
| 3 | [The library](03-library.md) | signature files, `Result`-based validation, C# interop |
| 4 | [Tests](04-unit-tests.md) | xUnit, theories, `InternalsVisibleTo` |
| 5 | [Using libraries](05-dependencies.md) | NuGet, central package management, lock files, the FSharp.Core rule |
| 6 | [The CLI & integration tests](06-cli.md) | Argu, exit codes, testing in-process and as a process |
| 7 | [Code quality](07-code-quality.md) | Fantomas as a local tool, warnings as errors |
| 8 | [Documentation & community files](08-docs.md) | README for F# and C#, CHANGELOG, CONTRIBUTING |
| 9 | [Continuous integration](09-ci.md) | GitHub Actions, `setup-dotnet`, locked restores, the oldest SDK |
| 10 | [Packaging & publishing](10-publishing.md) | package metadata, SourceLink, .NET tools, local feeds |
| 11 | [Releasing](11-release.md) | trusted publishing to nuget.org, self-contained binaries |
| 12 | [Maintenance](12-maintenance.md) | Dependabot, templates, the issue → PR → release loop |

The reference solution for each stage is in
[`solutions/fsharp/`](https://github.com/TahaHachana/shipwright/tree/main/solutions/fsharp).
Compare snapshots with `diff -r` to see exactly what a stage changes.

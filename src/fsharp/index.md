# F# track (coming soon)

This track is planned but not written yet. It will build the same
[`slug` project](../spec/slug.md) as every other track, through the same twelve
stages, the F# way.

| # | Stage | What it will cover in F# |
|---|-------|------------------------------|
| 1 | Isolated environment | dev container with the .NET SDK; `global.json` to pin the SDK |
| 2 | Repository & layout | `dotnet new sln`, `classlib` and `console` projects, `Directory.Build.props` |
| 3 | Library | records and modules, `Result` for errors, a C#-friendly surface |
| 4 | Unit tests | [Expecto](https://github.com/haf/expecto) or xUnit, FsCheck properties |
| 5 | Using libraries | NuGet, `PackageReference`, central package management, lock files |
| 6 | CLI & integration tests | [Argu](https://fsprojects.github.io/Argu/), a .NET tool, end-to-end tests |
| 7 | Code quality | [Fantomas](https://fsprojects.github.io/fantomas/), analyzers, `TreatWarningsAsErrors` |
| 8 | Docs & community | XML doc comments, [fsdocs](https://fsprojects.github.io/FSharp.Formatting/), the usual community files |
| 9 | CI | `actions/setup-dotnet`, a matrix over OSes |
| 10 | Packaging | `dotnet pack`, package metadata, SourceLink, publishing to NuGet.org |
| 11 | Release | SemVer, NuGet push with trusted publishing, a .NET global tool, self-contained binaries |
| 12 | Maintenance | Dependabot for NuGet, deprecating and unlisting packages |

Until then, the [Rust track](../rust/index.md) shows the complete format, and the
[ecosystem cheat sheet](../appendix/ecosystem-matrix.md) compares the tools.

**Want to help write it?** See [Contributing a track](../appendix/contributing.md).

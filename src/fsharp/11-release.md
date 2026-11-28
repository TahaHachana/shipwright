# Stage 11 — Releasing

<div class="stage-goal">

**Goal:** version 0.1.0: a dated changelog section, an annotated tag, and a
workflow that tests and packs once, builds self-contained binaries for Linux,
macOS and Windows, publishes to nuget.org with **trusted publishing**, and creates
a GitHub Release with notes and checksums.

**Why it matters:** a long-lived nuget.org API key in a CI secret is a classic
target. Trusted publishing replaces it with a key that lives for minutes and can
only be obtained by *your* workflow. Read
[Versions, changelogs and releases](../common/semver-and-changelogs.md) first.

</div>

## Task 11.1 — Changelog

The version lives in `Directory.Build.props` (`<Version>`) and is already
`0.1.0`. Rename `## [Unreleased]` to `## [0.1.0] - YYYY-MM-DD`, add a fresh
`## [Unreleased]`, and update the links.

- [ ] `CHANGELOG.md` has a dated `0.1.0` section

<details class="solution">
<summary>Solution</summary>

````markdown
{{#include ../../solutions/fsharp/11-release/CHANGELOG.md}}
````

</details>

## Task 11.2 — Configure trusted publishing

On [nuget.org](https://www.nuget.org): sign in, enable 2FA, then under
*Trusted Publishing* add a policy for your GitHub repository, the workflow file
`release.yml`, and the environment `nuget`. In your GitHub repository, create the
environment `nuget` (*Settings → Environments*) and a repository variable
`NUGET_USER` with your nuget.org username.

- [ ] nuget.org lists the policy

<details class="hint">
<summary>Hint 1 — how it works</summary>

The [`NuGet/login`](https://github.com/NuGet/login) action asks GitHub for a
signed OIDC token ("workflow `release.yml`, repo `you/slug`"), sends it to
nuget.org, and gets back an API key valid for a short time. Nothing secret is
stored in the repository or its settings. See
[trusted publishing on nuget.org](https://learn.microsoft.com/nuget/nuget-org/trusted-publishing).

</details>

## Task 11.3 — The release workflow

Create `.github/workflows/release.yml`, triggered by a `vX.Y.Z` tag, with jobs to:

1. **pack**: check the tag matches `<Version>`, restore in locked mode, test,
   `dotnet pack`, upload the packages as an artifact,
2. **binaries**: for `linux-x64`, `osx-arm64` and `win-x64`, a self-contained
   single-file `slug` executable (it runs without .NET installed), archived with
   the README, changelog and license,
3. **nuget**: in the `nuget` environment with `id-token: write`, log in with
   `NuGet/login` and push the packages,
4. **github-release**: notes from the changelog, all archives and packages, and
   `SHA256SUMS`.

- [ ] the workflow is committed and pushed **before** you tag

<details class="hint">
<summary>Hint 1 — reading the version</summary>

`dotnet msbuild src/Slug/Slug.fsproj -getProperty:Version` prints the evaluated
property, including what `Directory.Build.props` set.

</details>

<details class="hint">
<summary>Hint 2 — self-contained binaries</summary>

`dotnet publish src/Slug.Cli -c Release -r linux-x64 --self-contained -p:PublishSingleFile=true`
bundles the .NET runtime into one executable, about 80 MB. Don't enable
*trimming* or *Native AOT* here: F# and Argu use reflection that trimming can
break.

</details>

<details class="solution">
<summary>Solution</summary>

`.github/workflows/release.yml`:

```yaml
{{#include ../../solutions/fsharp/11-release/.github/workflows/release.yml}}
```

</details>

## Task 11.4 — Tag and release

Commit everything, make sure CI is green, then tag `v0.1.0` (annotated) and push
the tag. Publishing to nuget.org is optional in this book: your name will be there
for good. Without it, delete the `nuget` job and keep the GitHub release.

- [ ] the GitHub release has three archives, two `.nupkg`, two `.snupkg` and `SHA256SUMS`

<details class="solution">
<summary>Solution</summary>

```sh
git add -A && git commit -m "Release 0.1.0"
git push && gh run watch                    # CI green?
git tag -a v0.1.0 -m "v0.1.0"
git push origin v0.1.0
gh run watch                                # the Release workflow
dotnet tool install --global YourHandle.Slug.Cli && slug --version
```

nuget.org validates and indexes new packages for a few minutes before they can
be installed. A bad version can be *unlisted* (hidden from search, still
installable when pinned), never deleted. Release 0.1.1 instead.

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify fsharp 11
```

</div>

## Going further

- Sign the packages ([`dotnet nuget sign`](https://learn.microsoft.com/dotnet/core/tools/dotnet-nuget-sign)),
  or add [artifact attestations](https://docs.github.com/en/actions/security-for-github-actions/using-artifact-attestations)
  for the binaries.
- Publish the tool to a package manager such as WinGet or Homebrew.

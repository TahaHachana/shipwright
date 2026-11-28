# Stage 12 — Maintenance

<div class="stage-goal">

**Goal:** automated dependency updates (that leave your FSharp.Core floor alone),
issue and pull request templates, and one full maintenance cycle, from a feature
request to the 0.2.0 release.

**Why it matters:** releasing 0.1.0 is the beginning. Most of a project's life is
maintenance: updating dependencies, triaging issues, reviewing changes, cutting
releases. See [Open source hygiene](../common/open-source-hygiene.md#maintainer-habits).

</div>

## Task 12.1 — Dependabot

Add `.github/dependabot.yml` that updates NuGet packages weekly (grouped minor and
patch updates), including your local tools, and GitHub Actions monthly. Make
Dependabot **ignore FSharp.Core**.

- [ ] *Insights → Dependency graph → Dependabot* lists both ecosystems

<details class="hint">
<summary>Hint 1 — why ignore FSharp.Core?</summary>

To Dependabot, FSharp.Core 8.0.400 is "outdated". To you, it's a deliberate floor
(stage 5). Accepting its pull request would raise the minimum for every user of
your library.

</details>

<details class="solution">
<summary>Solution</summary>

```yaml
{{#include ../../solutions/fsharp/12-maintenance/.github/dependabot.yml}}
```

Dependabot's `nuget` ecosystem understands `Directory.Packages.props`, lock files
and `dotnet-tools.json`.

</details>

## Task 12.2 — Templates

Add issue forms (bug report, feature request), an issue template `config.yml`
that sends security reports to private reporting, and a pull request template.

- [ ] "New issue" on GitHub offers your forms

<details class="solution">
<summary>Solution</summary>

They're the same as in the [Rust track](../rust/12-maintenance.md#task-122--templates),
with .NET versions in the placeholders. The pull request checklist:

```markdown
{{#include ../../solutions/fsharp/12-maintenance/.github/pull_request_template.md}}
```

</details>

## Task 12.3 — The maintenance loop

A user writes: *"I always pass `--sep _` in my scripts. Could I set it once?"*
Go through the full loop:

1. **Issue**: open it with your feature form, label it, decide:
   `SLUG_SEP` and `SLUG_MAX` environment variables as defaults, options win.
2. **Branch**: `git switch -c env-defaults`.
3. **Change**: implement it, test it (your environment must not affect the
   tests), mention it in `--help`, add a changelog line.
4. **Pull request** with `Closes #<n>`. Wait for green CI and merge.
5. **Release**: a new feature in 0.x → **0.2.0** in `Directory.Build.props`. Date
   the changelog, tag, push.

- [ ] `SLUG_SEP=_ slug "a b"` prints `a_b`, and `--sep` still wins
- [ ] release `v0.2.0` exists

<details class="hint">
<summary>Hint 1 — Argu already does this</summary>

Mark a case with `[<CustomAppSettings("SLUG_SEP")>]` and parse with
`parser.Parse(argv, configurationReader = reader)`. Values come from `reader`
unless the command line overrides them. In production, pass
`ConfigurationReader.FromEnvironmentVariables()`. In tests, pass
`ConfigurationReader.FromDictionary(...)`, so the tests are isolated from your
shell by construction.

</details>

<details class="solution">
<summary>Solution</summary>

`src/Slug.Cli/Program.fs`:

```fsharp
{{#include ../../solutions/fsharp/12-maintenance/src/Slug.Cli/Program.fs}}
```

```sh
gh issue create --title "Set default separator via environment" --label enhancement
git switch -c env-defaults
# ... edit, test ...
git commit -am "Read SLUG_SEP and SLUG_MAX as defaults" && git push -u origin env-defaults
gh pr create --fill --body "Closes #1"
gh pr checks --watch && gh pr merge --squash --delete-branch
git switch main && git pull
# set <Version>0.2.0</Version>, date the changelog, then:
git commit -am "Release 0.2.0" && git push
git tag -a v0.2.0 -m "v0.2.0" && git push origin v0.2.0
```

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify fsharp 12
```

</div>

## You shipped it 🎉

You took an F# library from an empty directory to a maintained release: a pinned
SDK, an API checked by a signature file and usable from C#, centrally managed and
locked dependencies with a deliberate FSharp.Core floor, CI on three OSes,
SourceLinked packages and a .NET tool on nuget.org through trusted publishing,
self-contained binaries, and a maintenance routine.

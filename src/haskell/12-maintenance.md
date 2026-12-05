# Stage 12 — Maintenance

<div class="stage-goal">

**Goal:** automated update checks for your actions and your Haskell
dependencies, issue and pull request templates, how Hackage revisions work, and one full
maintenance cycle: a feature request becomes an issue, then a branch, a pull
request, and finally the 0.1.1.0 release.

**Why it matters:** releasing 0.1.0.0 is the beginning. Most of an open source
project's life is maintenance: updating dependencies, triaging issues,
reviewing changes, cutting releases. Good routines keep that sustainable. See
[Open source hygiene](../common/open-source-hygiene.md#maintainer-habits).

</div>

## Task 12.1 — Watch your dependencies

Dependabot can update the versions of your GitHub Actions, but it doesn't
support cabal. For Haskell dependencies, `cabal outdated` lists every dependency
whose latest release is outside your bounds. Add:

- `.github/dependabot.yml`, for GitHub Actions, monthly,
- `.github/workflows/outdated.yml`, a scheduled workflow that runs
  `cabal outdated` every week and fails if anything is outdated. GitHub emails you
  when a scheduled run fails.

- [ ] *Insights → Dependency graph → Dependabot* lists GitHub Actions
- [ ] running the outdated workflow by hand (`gh workflow run outdated.yml`) is green

<details class="hint">
<summary>Hint 1 — base is always "outdated"</summary>

`cabal outdated` reports that `base` has a newer version, because a newer GHC
exists. Supporting a new GHC isn't a routine update. It's a decision you make
in `tested-with` and the CI matrix. `--ignore=base` leaves it out, and
`--exit-code` makes the command fail when something is outdated.

</details>

<details class="solution">
<summary>Solution</summary>

`.github/dependabot.yml`:

```yaml
{{#include ../../solutions/haskell/12-maintenance/.github/dependabot.yml}}
```

`.github/workflows/outdated.yml`:

```yaml
{{#include ../../solutions/haskell/12-maintenance/.github/workflows/outdated.yml}}
```

When it fails, test the new version: widen the bound in a branch
(`text >=2.0 && <2.3`), move `index-state` forward so CI sees the release, and
let CI run every GHC. Green means you can merge.

</details>

## Task 12.2 — Hackage revisions

Your package isn't on Hackage, but revisions are a Haskell maintainer's
everyday tool, so learn them now. Imagine `slug` were published, `text-2.2` is
released tomorrow, and your package works with it unchanged. Users can't use
`yourhandle-slug-0.1.0.0` with it, because its bounds say `<2.2`. You don't
need a new release for that: Hackage lets maintainers *revise* the `.cabal`
file of a published version, to change its dependency bounds and a few metadata
fields.

- [ ] you know where to edit a revision, and what can't be revised

<details class="hint">
<summary>Hint 1</summary>

On a package's Hackage page, the maintainer's corner has **Edit package
information**. Browse the revisions of a popular package, such as
<https://hackage.haskell.org/package/aeson-2.2.3.0/revisions/>, to see real ones. Revisions can relax or tighten bounds, and fix the description
or links. They can't change code, the version or the package's modules. Every
revision is public (`/package/yourhandle-slug-0.1.0.0/revisions/`), and cabal
always uses the latest one. Tightening bounds is how you stop a solver from
picking an old version that is known to be broken.

</details>

<details class="solution">
<summary>Solution</summary>

For a published package:

1. Edit the bound in your repository too (`text >=2.0 && <2.3`), so the next
   release has it, and test it in CI.
2. On Hackage: *yourhandle-slug-0.1.0.0 → Edit package information → Edit
   .cabal file*, change the same bound, and publish the revision.
3. Mention it under `Unreleased` in your changelog: "Allow text 2.2 (also as a
   revision of 0.1.0.0)".

A package you no longer maintain can be marked **deprecated** in the same
corner, optionally pointing to a replacement. cabal then avoids it unless asked.

</details>

## Task 12.3 — Templates

Add:

- `.github/ISSUE_TEMPLATE/bug_report.yml`: an issue **form** that asks for input,
  expected vs. actual output, version, OS and GHC,
- `.github/ISSUE_TEMPLATE/feature_request.yml`: asks for the *problem* before the
  solution,
- `.github/ISSUE_TEMPLATE/config.yml`: disable blank issues and send security
  reports to private reporting,
- `.github/pull_request_template.md`: a short checklist.

- [ ] "New issue" on GitHub offers your forms

<details class="solution">
<summary>Solution</summary>

`bug_report.yml`:

```yaml
{{#include ../../solutions/haskell/12-maintenance/.github/ISSUE_TEMPLATE/bug_report.yml}}
```

`feature_request.yml`:

```yaml
{{#include ../../solutions/haskell/12-maintenance/.github/ISSUE_TEMPLATE/feature_request.yml}}
```

`config.yml`:

```yaml
{{#include ../../solutions/haskell/12-maintenance/.github/ISSUE_TEMPLATE/config.yml}}
```

`pull_request_template.md`:

````markdown
{{#include ../../solutions/haskell/12-maintenance/.github/pull_request_template.md}}
````

Create the labels the forms use (`bug`, `enhancement`, `triage`) under
*Issues → Labels*, or with `gh label create triage --color FBCA04`.

</details>

## Task 12.4 — The maintenance loop

A user writes in: *"I always pass `--sep _` in my scripts. Could I set it once?"*
Go through the full loop:

1. **Issue**: open it with your feature form. Triage: label it, and decide.
   (Decision: environment variables `SLUG_SEP` and `SLUG_MAX`, used as defaults,
   with flags taking precedence. An invalid value is a usage error, exit code 2.)
2. **Branch**: `git switch -c env-defaults`.
3. **Change**: implement it, test it (careful: tests must not be affected by
   variables set in *your* shell), mention it in `--help`, and add a changelog
   line under `Unreleased`.
4. **Pull request** with `Closes #<n>` in the description. Wait for green CI and
   merge.
5. **Release**: it's a new feature, so which version? Bump, date the changelog,
   tag, push.

- [ ] `SLUG_SEP=_ slug "a b"` prints `a_b`, and `--sep` still wins
- [ ] the issue was closed automatically by the merge
- [ ] release `v0.1.1.0` exists on GitHub

<details class="hint">
<summary>Hint 1 — optparse-applicative and the environment</summary>

optparse-applicative doesn't read environment variables. Parse `--sep` and
`--max` as `Maybe` values (`optional`), then fill in the `Nothing`s from
`lookupEnv` with the *same* parsing functions, so a bad `SLUG_SEP` gets the same
validation as a bad `--sep`. Only read a variable when its flag is missing: the
flag wins, even over an invalid variable.

</details>

<details class="hint">
<summary>Hint 2 — hermetic tests</summary>

`proc "slug" args` inherits *your* environment. Build the child's environment
yourself: `getEnvironment`, remove `SLUG_SEP` and `SLUG_MAX`, add what the test
needs, and pass it as the `env` field of the `CreateProcess`.

</details>

<details class="hint">
<summary>Hint 3 — which version?</summary>

A new, backwards-compatible feature → **minor** bump under the PVP:
0.1.0.0 → **0.1.1.0**. The library's API didn't change at all, but the package
contains both, and its behaviour as a whole gained a feature. Users with
`^>=0.1` get it automatically.

</details>

<details class="solution">
<summary>Solution</summary>

`app/Main.hs`:

```haskell
{{#include ../../solutions/haskell/12-maintenance/app/Main.hs}}
```

The new tests in `test-cli/Main.hs`:

```haskell
{{#include ../../solutions/haskell/12-maintenance/test-cli/Main.hs:12:22}}

-- ...

{{#include ../../solutions/haskell/12-maintenance/test-cli/Main.hs:74:}}
```

`CHANGELOG.md`:

````markdown
{{#include ../../solutions/haskell/12-maintenance/CHANGELOG.md}}
````

```sh
gh issue create --title "Set default separator via environment" --label enhancement
git switch -c env-defaults
# ... edit, test ...
git commit -am "Read SLUG_SEP and SLUG_MAX as defaults" && git push -u origin env-defaults
gh pr create --fill --body "Closes #1"
gh pr checks --watch && gh pr merge --squash --delete-branch

git switch main && git pull
# set version: 0.1.1.0 in yourhandle-slug.cabal, date the changelog, then:
cabal build all && git commit -am "Release 0.1.1.0"
git push && git tag -a v0.1.1.0 -m "v0.1.1.0" && git push origin v0.1.1.0
```

The release workflow builds the binaries and tarballs and creates the GitHub release.

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify haskell 12
```

</div>

## You shipped it 🎉

You took a project from an empty directory to a maintained open source
release: reproducible environment, clean history, tested library and CLI, CI on
four GHC versions and three OSes, a package ready for Hackage, binary releases, and a
maintenance routine.

Next steps:

- Do another track: the same project in a different ecosystem shows which
  practices are universal and which are cultural.
- Find a Haskell project you use and look for a `good first issue`. You now know
  what maintainers hope to see in a pull request.
- Keep your `slug` alive: answer the outdated workflow, and add the next GHC to
  `tested-with` and the CI matrix when it's released.

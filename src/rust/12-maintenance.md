# Stage 12 — Maintenance

<div class="stage-goal">

**Goal:** automated dependency updates, issue and pull request templates, and one
full maintenance cycle: a feature request becomes an issue, then a branch, a
pull request, and finally the 0.2.0 release.

**Why it matters:** releasing 0.1.0 is the beginning. Most of an open source
project's life is maintenance: updating dependencies, triaging issues,
reviewing changes, cutting releases. Good routines keep that sustainable. See
[Open source hygiene](../common/open-source-hygiene.md#maintainer-habits).

</div>

## Task 12.1 — Dependabot

Add `.github/dependabot.yml` to get pull requests that update:

- Cargo dependencies, weekly, with minor and patch updates **grouped** into one PR,
- GitHub Actions versions, monthly.

- [ ] after pushing, *Insights → Dependency graph → Dependabot* lists both ecosystems

<details class="hint">
<summary>Hint 1</summary>

Two entries under `updates:`, each with `package-ecosystem`, `directory: /` and
`schedule`. See [the configuration reference](https://docs.github.com/en/code-security/dependabot/working-with-dependabot/dependabot-options-reference),
especially `groups`.

</details>

<details class="solution">
<summary>Solution</summary>

```yaml
{{#include ../../solutions/rust/12-maintenance/.github/dependabot.yml}}
```

Your CI runs on Dependabot's pull requests like on any other. Green means you
can usually merge after a quick look at the changelog of what was bumped.

</details>

## Task 12.2 — Templates

Add:

- `.github/ISSUE_TEMPLATE/bug_report.yml`: an issue **form** that asks for input,
  expected vs. actual output, and version,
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
{{#include ../../solutions/rust/12-maintenance/.github/ISSUE_TEMPLATE/bug_report.yml}}
```

`feature_request.yml`:

```yaml
{{#include ../../solutions/rust/12-maintenance/.github/ISSUE_TEMPLATE/feature_request.yml}}
```

`config.yml`:

```yaml
{{#include ../../solutions/rust/12-maintenance/.github/ISSUE_TEMPLATE/config.yml}}
```

`pull_request_template.md`:

````markdown
{{#include ../../solutions/rust/12-maintenance/.github/pull_request_template.md}}
````

Create the labels the forms use (`bug`, `enhancement`, `triage`) under
*Issues → Labels*, or with `gh label create triage --color FBCA04`.

</details>

## Task 12.3 — The maintenance loop

A user writes in: *"I always pass `--sep _` in my scripts. Could I set it once?"*
Go through the full loop:

1. **Issue**: open it with your feature form. Triage: label it, and decide.
   (Decision: environment variables `SLUG_SEP` and `SLUG_MAX`, used as defaults,
   with flags taking precedence.)
2. **Branch**: `git switch -c env-defaults`.
3. **Change**: implement it, test it (careful: tests must not be affected by
   variables set in *your* shell), update `--help`, and add a changelog line under
   `Unreleased`.
4. **Pull request** with `Closes #<n>` in the description. Wait for green CI and
   merge.
5. **Release**: it's a new feature, so which version? Bump, date the changelog,
   tag, push, (publish).

- [ ] `SLUG_SEP=_ slug "a b"` prints `a_b`, and `--sep` still wins
- [ ] the issue was closed automatically by the merge
- [ ] release `v0.2.0` exists with binaries

<details class="hint">
<summary>Hint 1 — clap</summary>

Enable clap's `env` feature, then add `env = "SLUG_SEP"` to the argument
attribute. clap shows it in `--help` and gives the flag precedence.

</details>

<details class="hint">
<summary>Hint 2 — hermetic tests</summary>

`assert_cmd` runs your binary with *your* environment. In the helper that builds
the command, call `.env_remove("SLUG_SEP").env_remove("SLUG_MAX")`, and set them
explicitly with `.env(…)` in the tests that need them.

</details>

<details class="hint">
<summary>Hint 3 — which version?</summary>

A new, backwards-compatible feature → **minor** bump. In 0.x that's 0.1.0 →
**0.2.0**. Both crates share the workspace version, so the library goes to 0.2.0
too, even though its API didn't change. That's a trade-off of lockstep versioning,
so say so in the changelog. (Independent versions are the alternative. Tools like
release-plz handle them.)

</details>

<details class="solution">
<summary>Solution</summary>

The changed argument definitions in `crates/slug-cli/src/main.rs`:

```rust,ignore
{{#include ../../solutions/rust/12-maintenance/crates/slug-cli/src/main.rs:18:31}}
```

New tests in `crates/slug-cli/tests/cli.rs`:

```rust,ignore
{{#include ../../solutions/rust/12-maintenance/crates/slug-cli/tests/cli.rs:6:11}}

// ...

{{#include ../../solutions/rust/12-maintenance/crates/slug-cli/tests/cli.rs:77:}}
```

`CHANGELOG.md`:

````markdown
{{#include ../../solutions/rust/12-maintenance/CHANGELOG.md}}
````

```sh
gh issue create --title "Set default separator via environment" --label enhancement
git switch -c env-defaults
cargo add -p yourhandle-slug-cli clap --features env
# ... edit, test ...
git commit -am "Read SLUG_SEP and SLUG_MAX as defaults" && git push -u origin env-defaults
gh pr create --fill --body "Closes #1"
gh pr checks --watch && gh pr merge --squash --delete-branch

git switch main && git pull
# bump version to 0.2.0 in Cargo.toml and in the CLI's dependency on the library,
# date the changelog, then:
cargo build && git commit -am "Release 0.2.0"
git push && git tag -a v0.2.0 -m "v0.2.0" && git push origin v0.2.0
# the release workflow also publishes to crates.io, if you opted in
```

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify rust 12
```

</div>

## You shipped it 🎉

You took a project from an empty directory to a maintained open source
release: reproducible environment, clean history, tested library and CLI, CI on
three OSes, published packages, binary releases, and a maintenance routine.

Next steps:

- Do another track: the same project in a different ecosystem shows which
  practices are universal and which are cultural.
- Find a project you use and look for a `good first issue`. You now know what
  maintainers hope to see in a pull request.
- Keep your `slug` alive: merge Dependabot PRs, and try `cargo semver-checks`
  before your next release.

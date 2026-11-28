# Stage 12 — Maintenance

<div class="stage-goal">

**Goal:** automated dependency updates, issue and pull request templates, and one
full maintenance cycle, from a feature request to the 0.2.0 release.

**Why it matters:** releasing 0.1.0 is the beginning. Most of a project's life is
maintenance: updating dependencies, triaging issues, reviewing changes, cutting
releases. See [Open source hygiene](../common/open-source-hygiene.md#maintainer-habits).

</div>

## Task 12.1 — Dependabot

Add `.github/dependabot.yml` that updates Go modules weekly (minor and patch
updates grouped into one PR) and GitHub Actions monthly.

- [ ] *Insights → Dependency graph → Dependabot* lists both ecosystems

<details class="solution">
<summary>Solution</summary>

```yaml
{{#include ../../solutions/go/12-maintenance/.github/dependabot.yml}}
```

Dependabot runs `go mod tidy` for you, and your CI checks the result.

</details>

## Task 12.2 — Templates

Add issue forms (bug report, feature request), an issue template `config.yml`
that sends security reports to private reporting, and a pull request template.

- [ ] "New issue" on GitHub offers your forms

<details class="solution">
<summary>Solution</summary>

They're the same as in the [Rust track](../rust/12-maintenance.md#task-122--templates),
with Go versions in the placeholders. The pull request checklist:

```markdown
{{#include ../../solutions/go/12-maintenance/.github/pull_request_template.md}}
```

</details>

## Task 12.3 — The maintenance loop

A user writes: *"I always pass `--sep _` in my scripts. Could I set it once?"*
Go through the full loop:

1. **Issue**: open it with your feature form, label it, decide:
   `SLUG_SEP` and `SLUG_MAX` environment variables as defaults, flags win.
2. **Branch**: `git switch -c env-defaults`.
3. **Change**: implement it, test it (your shell's variables must not affect the
   tests), mention it in `--help`, add a changelog line.
4. **Pull request** with `Closes #<n>`. Wait for green CI and merge.
5. **Release**: a new feature in 0.x → **0.2.0**. Date the changelog, tag, push.

- [ ] `SLUG_SEP=_ slug "a b"` prints `a_b`, and `--sep` still wins
- [ ] release `v0.2.0` exists with binaries, and `go list -m github.com/YOUR-USER/slug@latest` says `v0.2.0`

<details class="hint">
<summary>Hint 1 — inject the environment</summary>

Don't call `os.Getenv` inside `run`. Pass it in:
`run(args []string, getenv func(string) string, …)`. `main` passes `os.Getenv`,
and tests pass a function backed by a map. The tests are then isolated from your
shell *by construction*, and you need no clean-up code.

</details>

<details class="hint">
<summary>Hint 2 — precedence</summary>

Apply the environment *after* defining the flags (defining a flag assigns its
default value) and *before* `fs.Parse`, which then overwrites what the user set
explicitly.

</details>

<details class="solution">
<summary>Solution</summary>

`cmd/slug/main.go`:

```go
{{#include ../../solutions/go/12-maintenance/cmd/slug/main.go}}
```

New tests in `cmd/slug/main_test.go`:

```go
{{#include ../../solutions/go/12-maintenance/cmd/slug/main_test.go:13:26}}

// ...

{{#include ../../solutions/go/12-maintenance/cmd/slug/main_test.go:64:78}}
```

```sh
gh issue create --title "Set default separator via environment" --label enhancement
git switch -c env-defaults
# ... edit, test ...
git commit -am "Read SLUG_SEP and SLUG_MAX as defaults" && git push -u origin env-defaults
gh pr create --fill --body "Closes #1"
gh pr checks --watch && gh pr merge --squash --delete-branch
git switch main && git pull
# date the changelog section, then:
git commit -am "Release 0.2.0" && git push
git tag -a v0.2.0 -m "v0.2.0" && git push origin v0.2.0
```

</details>

## A note on v2

One day you may need a breaking change, which means a new major version. Go
handles that differently from every other ecosystem: from v2 on, the major version
is **part of the module path** (`module github.com/YOUR-USER/slug/v2`), so
`slug` and `slug/v2` are different modules that can even be used side by side.
Read [Go Modules: v2 and Beyond](https://go.dev/blog/v2-go-modules) before you
need it, and stay on v0/v1 as long as you reasonably can.

## Check your work

<div class="checkpoint">

```sh
shipwright-verify go 12
```

</div>

## You shipped it 🎉

You took a Go module from an empty directory to a maintained release: a pinned
toolchain, idiomatic API, table-driven tests and examples, CI on three OSes, a
module on the proxy and pkg.go.dev, binaries for six platforms, and a
maintenance routine.

If you did the Rust track too, compare: what did Go make simpler, and what did
it make you do by convention instead of by tooling?

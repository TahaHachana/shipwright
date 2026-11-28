# Stage 8 — Documentation & community files

<div class="stage-goal">

**Goal:** API docs that read well with `go doc` and on pkg.go.dev, a README that
sells and teaches the project, a changelog ready for the first release, and the
files that tell people how to contribute and report security issues.

**Why it matters:** documentation decides whether anyone uses your code.
Community files decide whether they contribute. See
[Open source hygiene](../common/open-source-hygiene.md).

</div>

## Task 8.1 — Read your API docs like a user

Run `go doc -all .` and `go doc New`. Every exported name should have a doc
comment starting with its name, and the package comment should get a newcomer
going in ten seconds. To preview pkg.go.dev locally:

```sh
go run golang.org/x/pkgsite/cmd/pkgsite@latest -open .
```

- [ ] every exported identifier has a doc comment
- [ ] the examples from stage 4 show up next to `Make` and `New`

## Task 8.2 — Rewrite the README

Turn the stage 2 README into a real front page: name and pitch, an example,
**Install the CLI** (`go install …@latest`), **Use the CLI**, **Use the
package** (`go get` and a complete program), **Supported Go versions**,
**Contributing**, **License**.

- [ ] the Go example compiles if pasted into a `main.go`

<details class="hint">
<summary>Hint 1</summary>

`go install github.com/YOUR-USER/slug/cmd/slug@latest` already works now, with
no release at all: `@latest` falls back to a pseudo-version of your default
branch. In stage 10 you'll see why tags are still better.

</details>

<details class="solution">
<summary>Solution</summary>

````markdown
{{#include ../../solutions/go/08-docs/README.md}}
````

</details>

## Task 8.3 — Changelog and community files

Create `CHANGELOG.md` ([Keep a Changelog](https://keepachangelog.com) format,
everything so far under `## [Unreleased]`), `CONTRIBUTING.md` (setup,
hooks, checks to run before a pull request), `CODE_OF_CONDUCT.md`, and
`SECURITY.md`. Enable **Private vulnerability reporting** in the repository
settings.

- [ ] GitHub's *Insights → Community Standards* page is (almost) all green

<details class="solution">
<summary>Solution</summary>

`CHANGELOG.md`:

````markdown
{{#include ../../solutions/go/08-docs/CHANGELOG.md}}
````

`CONTRIBUTING.md`:

````markdown
{{#include ../../solutions/go/08-docs/CONTRIBUTING.md}}
````

`CODE_OF_CONDUCT.md` and `SECURITY.md` are the same as in the
[Rust track](../rust/08-docs.md#task-84--contributing-conduct-security).

```sh
git add -A && git commit -m "Add contributor documentation and changelog"
git push
```

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify go 8
```

</div>

## Going further

- Read [Go Doc Comments](https://go.dev/doc/comment): headings, lists, links and
  code blocks all work in doc comments.
- Mark an API as deprecated with a paragraph starting `Deprecated:`. Tools and
  pkg.go.dev recognize it.

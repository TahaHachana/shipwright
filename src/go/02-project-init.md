# Stage 2 — Git repository & project layout

<div class="stage-goal">

**Goal:** a git repository with a license, a README, the package at the module
root and the command in `cmd/slug`, pushed to GitHub.

**Why it matters:** in Go, the layout *is* the API. The module path and directory
structure decide the import paths people type, and changing them later breaks
every user.

</div>

## Task 2.1 — Initialize the repository

Create a git repository on branch `main`, with:

- a `.gitignore` for what `go build` and your release tooling produce,
- an `.editorconfig` matching `gofmt`, which indents with **tabs**.

- [ ] `git status` works and shows branch `main`

<details class="hint">
<summary>Hint 1 — what to ignore</summary>

Go keeps build caches outside the repository (`go env GOCACHE`), so there's
very little to ignore: a binary built in the root with `go build`, and the
`dist/` directory GoReleaser creates in stage 11.

</details>

<details class="solution">
<summary>Solution</summary>

```sh
git init -b main
```

`.gitignore`:

```gitignore
{{#include ../../solutions/go/02-project-init/.gitignore}}
```

`.editorconfig`:

```ini
{{#include ../../solutions/go/02-project-init/.editorconfig}}
```

</details>

## Task 2.2 — License it

Go projects mostly use BSD-3-Clause (like Go itself) or MIT. Pick one and add the
full text as `LICENSE` at the root. pkg.go.dev detects the license from that file,
and **only shows documentation for modules with a recognized license**.

- [ ] `LICENSE` contains the full text

<details class="solution">
<summary>Solution</summary>

The reference solution uses MIT:

```text
{{#include ../../solutions/go/02-project-init/LICENSE}}
```

Unlike Cargo, Go has no license field in `go.mod`: the file is the declaration.

</details>

## Task 2.3 — Lay out the module

Use the most common layout for "a library with a command":

```text
slug/
├── go.mod          module github.com/YOUR-USER/slug
├── doc.go          package slug   ← the library, imported as github.com/YOUR-USER/slug
└── cmd/
    └── slug/
        └── main.go package main   ← the command: go install github.com/YOUR-USER/slug/cmd/slug@latest
```

Give the package a doc comment, and make the command print a placeholder.

- [ ] `go build ./...` and `go vet ./...` pass
- [ ] `go run ./cmd/slug` prints something

<details class="hint">
<summary>Hint 1 — why not a separate module for the CLI?</summary>

One module is simpler: one `go.mod`, one version, one tag. It works well as long
as the command doesn't pull in heavy dependencies that library users would then
download too. We'll use only the standard library for the CLI, so it stays
lightweight. Big projects sometimes split into several modules, at a cost in
release complexity.

</details>

<details class="hint">
<summary>Hint 2 — what about internal/ and pkg/?</summary>

`internal/` is special: packages under it can only be imported by your module,
which is useful for code you don't want to support publicly. `pkg/` is just a
convention, and you don't need it. See [Organizing a Go module](https://go.dev/doc/modules/layout).

</details>

<details class="solution">
<summary>Solution</summary>

`doc.go`:

```go
{{#include ../../solutions/go/02-project-init/doc.go}}
```

`cmd/slug/main.go`:

```go
{{#include ../../solutions/go/02-project-init/cmd/slug/main.go}}
```

</details>

## Task 2.4 — README, commit, publish

Write a short `README.md` (what it is, an example, the layout, the license),
commit, and push to a new **public** GitHub repository whose path matches your
module path.

- [ ] `git remote get-url origin` points to `github.com/YOUR-USER/slug`

<details class="solution">
<summary>Solution</summary>

````markdown
{{#include ../../solutions/go/02-project-init/README.md}}
````

```sh
git add -A
git commit -m "Create Go module with library and command layout"
gh auth login
gh repo create slug --public --source . --push
```

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify go 2
```

</div>

## Going further

- Protect `main` with a ruleset (see
  [Git and GitHub for maintainers](../common/git-and-github.md#protect-main)).
- Read [Organizing a Go module](https://go.dev/doc/modules/layout) for the other
  common layouts.

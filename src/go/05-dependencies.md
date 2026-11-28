# Stage 5 — Using libraries

<div class="stage-goal">

**Goal:** transliterate Unicode with a third-party module, understand `go.mod`,
`go.sum` and Go's version selection, pass the **full** spec, and know how to use a
module from the proxy, a git commit, or a local checkout.

**Why it matters:** every dependency is code you ship to your users. Go's module
system is deliberately simple and reproducible, and knowing it well is part of
being a good Go maintainer.

</div>

## Task 5.1 — Choose a module

Search [pkg.go.dev](https://pkg.go.dev) for transliteration modules and compare
the candidates on:

- **license**: shown on pkg.go.dev, and compatible with yours?
- **maintenance**: is there a recent *tagged version*, or only pseudo-versions?
- **adoption**: the *Imported by* count,
- **weight**: does it have its own dependencies?
- **API fit**: does it handle the spec's Unicode vectors?

- [ ] you can explain your choice in one sentence (put it in the commit message!)

<details class="hint">
<summary>Hint 1 — three real candidates</summary>

| Module | License | Latest release | Dependencies |
|--------|---------|----------------|--------------|
| [`github.com/anyascii/go`](https://pkg.go.dev/github.com/anyascii/go) | ISC | v0.3.3 (2025) | none |
| [`github.com/mozillazg/go-unidecode`](https://pkg.go.dev/github.com/mozillazg/go-unidecode) | MIT | v0.2.0 (2022) | none |
| [`github.com/rainycape/unidecode`](https://pkg.go.dev/github.com/rainycape/unidecode) | Apache-2.0 | *no tags*: a 2015 pseudo-version | none |

All three pass our vectors. The last one shows a warning sign: a module with no
tagged release since 2015 gets no fixes, and you depend on a raw commit. The
reference solution uses `anyascii`.

</details>

## Task 5.2 — Add it and read what changed

Add the module and look at what happened:

- [ ] `go.mod` has a `require` line **without** `// indirect`
- [ ] `go.sum` exists, and you can explain what it's for
- [ ] `go mod tidy -diff` prints nothing

<details class="hint">
<summary>Hint 1 — the // indirect surprise</summary>

If you run `go get github.com/anyascii/go` *before* importing it, `go.mod` marks
it `// indirect` ("required, but no package of yours imports it"). After you
add the import, run `go mod tidy`: it fixes markers, adds what's missing,
removes what's unused, and updates `go.sum`. Make running it a habit.

</details>

<details class="hint">
<summary>Hint 2 — what the files mean</summary>

- `require github.com/anyascii/go v0.3.3` is a **minimum**. Go uses
  [Minimal Version Selection](https://research.swtch.com/vgo-mvs): the build
  uses the *highest of the minimums* required anywhere in the dependency graph,
  never "the latest". So builds are reproducible without a lockfile, and
  `go.mod` effectively is one.
- `go.sum` holds cryptographic hashes of every module version used, checked
  against the public [checksum database](https://sum.golang.org). Nobody can
  silently change what `v0.3.3` contains. Commit it.

</details>

<details class="solution">
<summary>Solution</summary>

```sh
go get github.com/anyascii/go@v0.3.3
# ... add the import (task 5.3), then:
go mod tidy
```

`go.mod`:

```text
{{#include ../../solutions/go/05-dependencies/go.mod}}
```

</details>

## Task 5.3 — Use it

Transliterate the input before the existing loop (spec step 1). Then update the
internal test that documented the old behaviour, and remove the `t.Skip` and the
`Unicode` field from the vector test.

- [ ] `go test ./...` passes **all** vectors, Unicode ones included

<details class="hint">
<summary>Hint 1</summary>

The module path is `github.com/anyascii/go`, but its package is named
`anyascii`. Import paths and package names don't have to match. pkg.go.dev shows
the package name. When they differ, name the import explicitly so readers aren't
surprised: `anyascii "github.com/anyascii/go"`. (`goimports`, which you'll meet in
stage 7, insists on it.)

</details>

<details class="solution">
<summary>Solution</summary>

The changed part of `slug.go`:

```go
{{#include ../../solutions/go/05-dependencies/slug.go:97:106}}
	// ... the loop is unchanged, but ranges over ascii
```

Also add an `ExampleMake_unicode`. Then:

```sh
go test ./...
git add -A
git commit -m "Transliterate non-ASCII text with anyascii" \
  -m "anyascii is ISC-licensed, dependency-free and actively released."
```

</details>

## Task 5.4 — Dependencies from source

Try each of these **temporarily**, on a throwaway branch:

1. **Any commit**: `go get github.com/anyascii/go@<commit-hash>` (from its GitHub
   history). Look at the version that lands in `go.mod`.
2. **A local checkout**: clone the module next to your project, add
   `replace github.com/anyascii/go => ../go` to `go.mod`, put a `println` in
   its code, and run your tests.
3. **A workspace**: undo the `replace`, then `go work init . ../go`. Same effect,
   but in a `go.work` file you don't commit.

- [ ] you know when to use each one

<details class="solution">
<summary>Solution: when to use what</summary>

| Source | Use it when | Effect on your users |
|--------|-------------|----------------------|
| tagged version (`@v0.3.3`) | the normal case | they get at least that version |
| commit (`@abc123`) | you need an unreleased fix | a pseudo-version like `v0.3.4-0.20260101120000-abc123def456`, which sorts correctly against tags |
| `replace` in `go.mod` | local experiments, forks | **ignored** in modules that depend on you: only the main module's replaces apply |
| `go.work` | developing several modules together | none: keep `go.work` out of git |

Clean up: `git switch main && git branch -D <throwaway-branch>`.

</details>

## Task 5.5 — Check for vulnerabilities

```sh
go install golang.org/x/vuln/cmd/govulncheck@latest
govulncheck ./...
go mod verify     # your module cache still matches go.sum
```

`govulncheck` only reports vulnerabilities in code your program actually *calls*,
which makes it unusually low-noise.

- [ ] `govulncheck ./...` reports no vulnerabilities

## Check your work

<div class="checkpoint">

```sh
shipwright-verify go 5
```

</div>

## Going further

- `go mod graph` and `go mod why github.com/anyascii/go` explain your
  dependency graph.
- `go list -m -u all` shows available updates. `go get -u ./...` applies them.
- Read [Go Modules Reference: minimal version selection](https://go.dev/ref/mod#minimal-version-selection).

# Stage 7 — Code quality

<div class="stage-goal">

**Goal:** formatting and vetting enforced, a linter configured in the repository,
your minimum Go version *proven* to work, and a git hook that catches problems
before they're committed.

**Why it matters:** `gofmt` ended style debates in Go years ago, and contributors
expect it. Linters catch real bugs (unchecked errors, misused `errors`
comparisons), and committed configuration means everyone gets the same results.

</div>

## Task 7.1 — gofmt and go vet

Both ship with Go. `gofmt -l .` lists files whose formatting differs, and
`go vet ./...` finds suspicious constructs (wrong `Printf` verbs, unreachable code,
copied locks…).

- [ ] `gofmt -l .` prints nothing
- [ ] `go vet ./...` passes

## Task 7.2 — golangci-lint

[golangci-lint](https://golangci-lint.run) runs dozens of linters in one fast
pass. Install it ([instructions](https://golangci-lint.run/welcome/install/)),
then create `.golangci.yml` that keeps the `standard` set and adds a few
widely-used linters, plus the `gofmt` and `goimports` formatters.

- [ ] `golangci-lint run` passes

<details class="hint">
<summary>Hint 1 — configuration format</summary>

Version 2 of golangci-lint uses a new format, starting with `version: "2"`.
`linters.default: standard` enables errcheck, govet, ineffassign, staticcheck
and unused. Add more under `linters.enable`. `golangci-lint linters` lists them
all, and `golangci-lint migrate` converts old v1 files.

</details>

<details class="hint">
<summary>Hint 2 — good additions</summary>

`errorlint` (errors compared with `==` instead of `errors.Is`), `revive` (doc
comments, naming), `gocritic`, `misspell`. Add linters one at a time and fix what
they find: a linter you've silenced everywhere is just noise.

</details>

<details class="hint">
<summary>Hint 3 — what it will find</summary>

Two kinds of findings:

- **errcheck** flags every ignored error from `fmt.Fprintln(stderr, …)` and
  `fmt.Fprintln(out, …)`. Here both are deliberate: a failed write to stderr has
  nowhere to be reported, and `out` is a `bufio.Writer`, whose errors are sticky
  and checked once at `Flush`. Don't sprinkle `_, _ =` everywhere: exclude
  those functions in the config, **with a comment saying why**.
- **goimports**, if you imported `github.com/anyascii/go` without a name: the
  package is called `anyascii`, so name the import explicitly.

Only 3 issues of each kind are shown by default: fix them and re-run.

</details>

<details class="solution">
<summary>Solution</summary>

`.golangci.yml`:

```yaml
{{#include ../../solutions/go/07-code-quality/.golangci.yml}}
```

</details>

## Task 7.3 — Prove your minimum Go version

`go.mod` says `go 1.26.0`, but you develop with 1.27. Prove that 1.26 really works.

- [ ] `go test ./...` passes with Go 1.26

<details class="hint">
<summary>Hint 1</summary>

`GOTOOLCHAIN` overrides `go.mod` for one command:
`GOTOOLCHAIN=go1.26.11 go test ./...` downloads and uses exactly that release.
Find the latest 1.26 patch release on [go.dev/dl](https://go.dev/dl/).

</details>

<details class="solution">
<summary>Solution</summary>

```console
$ GOTOOLCHAIN=go1.26.11 go version
go version go1.26.11 linux/amd64
$ GOTOOLCHAIN=go1.26.11 go test ./...
ok  	github.com/your-user/slug	0.002s
ok  	github.com/your-user/slug/cmd/slug	0.121s
```

Raising the `go` line forces every project that depends on you to raise theirs.
Do it deliberately, and say so in the changelog.

</details>

## Task 7.4 — A pre-commit hook everyone can use

Store a `pre-commit` hook in a committed `.githooks/` directory that runs gofmt,
go vet and golangci-lint, and point git at it.

- [ ] `.githooks/pre-commit` is executable and committed
- [ ] `git config core.hooksPath` prints `.githooks`

<details class="solution">
<summary>Solution</summary>

`.githooks/pre-commit`:

```sh
{{#include ../../solutions/go/07-code-quality/.githooks/pre-commit}}
```

```sh
chmod +x .githooks/pre-commit
git config core.hooksPath .githooks
git add -A && git commit -m "Add linting and a pre-commit hook"
```

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify go 7
```

</div>

## Going further

- `staticcheck` alone (`go install honnef.co/go/tools/cmd/staticcheck@latest`)
  is the most respected single Go linter. golangci-lint includes it.
- `golangci-lint run --fix` applies the fixes it can.
- `go fix ./...` modernizes code for newer Go releases.

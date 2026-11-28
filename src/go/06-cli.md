# Stage 6 — The CLI & integration tests

<div class="stage-goal">

**Goal:** a `slug` command that follows the [spec's CLI](../spec/slug.md#command-line-interface),
including exit codes, built with only the standard library and tested both
in-process and as a real binary.

**Why it matters:** a CLI is an API too. Scripts depend on its output, flags and
exit codes. In Go, structuring `main` so it can be tested is a skill of its own.

</div>

## Task 6.1 — A testable main

`main` is hard to test: it reads `os.Args`, writes to `os.Stdout` and calls
`os.Exit`. Move everything into

```go
func run(args []string, stdin io.Reader, stdout, stderr io.Writer) int
```

and make `main` a one-liner: `os.Exit(run(os.Args[1:], os.Stdin, os.Stdout, os.Stderr))`.

- [ ] `main` contains no logic

## Task 6.2 — Flags with the standard library

Implement the CLI with the [`flag`](https://pkg.go.dev/flag) package:

- text arguments → one slug from all of them joined with spaces,
- no arguments → one slug per line of standard input,
- `--sep/-s`, `--max/-m`, `--keep-case/-k`, `--version/-V`, `--help/-h`,
- an invalid separator or negative `--max`: message on stderr, exit code **2**;
  an I/O error: exit code **1**; `--help`: exit code **0**.

- [ ] `go run ./cmd/slug "Hello, World!"` prints `hello-world`
- [ ] `go run ./cmd/slug --sep x foo; echo $?` prints an error and `2`

<details class="hint">
<summary>Hint 1 — a FlagSet you control</summary>

Use `fs := flag.NewFlagSet("slug", flag.ContinueOnError)` and
`fs.SetOutput(stderr)` instead of the global `flag` functions. Then `fs.Parse`
*returns* errors instead of exiting, and `run` decides the exit code. Return 0
for `errors.Is(err, flag.ErrHelp)`, 2 for anything else.

</details>

<details class="hint">
<summary>Hint 2 — validating --sep through the library</summary>

Implement [`flag.Value`](https://pkg.go.dev/flag#Value) (methods `String` and
`Set`) for the separator. In `Set`, call `slug.New(slug.WithSeparator(r))` and
return its error: the rule lives in one place, the library. Register the same
variable under both names: `fs.Var(&sep, "sep", …)` and `fs.Var(&sep, "s", …)`.

</details>

<details class="hint">
<summary>Hint 3 — flags before arguments</summary>

The `flag` package stops at the first non-flag argument, so
`slug "a b" --sep _` treats `--sep` as text. That's standard behaviour for
programs built on `flag`. Document it in the README.

</details>

<details class="hint">
<summary>Hint 4 — was --max given?</summary>

`--max 0` (empty slug) differs from no `--max` at all. After parsing,
`fs.Visit` calls a function for each flag that was *set*.

</details>

<details class="solution">
<summary>Solution</summary>

`cmd/slug/main.go`:

```go
{{#include ../../solutions/go/06-cli/cmd/slug/main.go}}
```

`version` is a variable so that release builds can set it with `-ldflags`. More
on that in stage 10.

</details>

## Task 6.3 — Test it

In `cmd/slug/main_test.go` (`package main`):

1. a **table-driven test of `run`**: arguments, stdin, all flags, both kinds of
   bad separator, a negative `--max`, an unknown flag, `--help`, `--version`,
   checking exit code, stdout and stderr,
2. **one test that builds the real binary** with `go build` into `t.TempDir()`
   and runs it with `os/exec`, to check what in-process tests can't (that `main`
   wires `run` to the real streams and exit code).

- [ ] `go test ./...` passes, and `go test -short ./...` skips the binary test

<details class="hint">
<summary>Hint 1 — reading an exit code</summary>

`cmd.Run()` returns an `*exec.ExitError` for a non-zero exit:

```go
var exitErr *exec.ExitError
if errors.As(err, &exitErr) && exitErr.ExitCode() == 2 { /* ok */ }
```

On Windows the binary needs a `.exe` suffix: check `runtime.GOOS`.

</details>

<details class="solution">
<summary>Solution</summary>

`cmd/slug/main_test.go`:

```go
{{#include ../../solutions/go/06-cli/cmd/slug/main_test.go}}
```

```sh
go test ./...
git add -A && git commit -m "Add slug command"
```

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify go 6
```

</div>

## Going further

- `go install ./cmd/slug` puts `slug` in `$(go env GOPATH)/bin`.
- Want GNU-style flags (`-abc`, flags after arguments, `--sep` but not `-sep`)?
  [`spf13/pflag`](https://github.com/spf13/pflag) is a drop-in replacement, and
  [`cobra`](https://github.com/spf13/cobra) adds subcommands. What would adding
  either cost the *library's* users, given that the CLI shares their module?
- [`testscript`](https://pkg.go.dev/github.com/rogpeppe/go-internal/testscript)
  (from the Go team's own test tooling) writes CLI tests as small shell-like scripts.

# Stage 1 — Development environment

<div class="stage-goal">

**Goal:** a project directory with a `go.mod` that pins the Go release everyone
builds with, and declares the oldest one you support.

**Why it matters:** the first thing a would-be contributor does is try to build
your project. Go makes pinning unusually easy: one line in `go.mod`, and every
`go` command downloads and uses the right release by itself.

</div>

Read [Isolated environments](../common/environments.md) first if toolchain
pinning is new to you.

## Task 1.1 — Install the tools

Install any Go release, 1.21 or newer, from [go.dev/dl](https://go.dev/dl/) or
your package manager, and the [GitHub CLI](https://cli.github.com) (`gh`),
which you'll use from stage 2 on. The Go you install only has to be recent
enough to read `go.mod`: it fetches the exact release your project pins by itself.

- [ ] `go version` prints go1.21 or newer
- [ ] `gh --version` prints a version

<details class="hint">
<summary>Hint 1 — the language server</summary>

`go install golang.org/x/tools/gopls@latest` installs `gopls`, the language
server most editors use for Go, into `$(go env GOPATH)/bin`. Put that directory
on your `PATH`.

</details>

## Task 1.2 — Pin the toolchain in go.mod

Create a directory `slug` (your repository from now on). `go.mod` defines your
*module*. Its path is the import path people will use. It also carries two
version lines:

- `go 1.26.0` is the **minimum** Go version needed to build your module. It
  applies to your *users* too: a project that depends on you must use at least
  this version. Keep it low, for example at the oldest release the Go team
  [still supports](https://go.dev/doc/devel/release#policy) (the last two).
- `toolchain go1.27.4` is the version **you** develop with. When an older `go`
  command runs in this directory, it downloads this release and switches to it
  (because `GOTOOLCHAIN=auto` is the default).

Create the module with your future GitHub path, then set both lines.

- [ ] `go.mod` has a `module`, a `go` and a `toolchain` line
- [ ] `go version` inside the project prints the pinned toolchain

<details class="hint">
<summary>Hint 1</summary>

`go mod init github.com/YOUR-USER/slug` writes the module line and a `go` line
with *your* current version. Then adjust both lines with `go mod edit -go=…`
and `go mod edit -toolchain=…`. Find the latest release on
[go.dev/dl](https://go.dev/dl/).

</details>

<details class="hint">
<summary>Hint 2 — it didn't switch?</summary>

Check `go env GOTOOLCHAIN`. If it says `local`, something (an environment
variable, `go env -w`, or a distribution's packaging) disabled switching.
`go env -u GOTOOLCHAIN` resets it.

</details>

<details class="solution">
<summary>Solution</summary>

```sh
mkdir slug && cd slug
go mod init github.com/YOUR-USER/slug
go mod edit -go=1.26.0 -toolchain=go1.27.4
go version         # go: downloading go1.27.4 ... then: go version go1.27.4
```

`go.mod`:

```text
{{#include ../../solutions/go/01-dev-environment/go.mod}}
```

The solutions use `github.com/your-user/slug`. Use your real GitHub username
from the start: changing a module path later means changing every import.

</details>

## Check your work

<div class="checkpoint">

Install the checker (see [How to use this book](../how-to-use.md#installing-the-checker)),
then from the project root:

```sh
shipwright-verify go 1
```

</div>

## Going further

- Read [Go Toolchains](https://go.dev/doc/toolchain) for the full story of
  `GOTOOLCHAIN`, `go` and `toolchain` lines.
- `go env GOROOT` inside and outside the project shows where each toolchain lives.

# Stage 1 — Isolated dev environment

<div class="stage-goal">

**Goal:** a project directory with a dev container and a `go.mod` that pins the
Go release everyone builds with, and declares the oldest one you support.

**Why it matters:** the first thing a would-be contributor does is try to build
your project. Go makes pinning unusually easy: one line in `go.mod`, and every
`go` command downloads and uses the right release by itself.

</div>

Read [Isolated environments & dev containers](../common/devcontainers.md) first if
dev containers are new to you.

## Task 1.1 — Install the tools

Install a container engine (Podman or Docker) and the dev container CLI.

- [ ] `podman --version` (or `docker --version`) prints a version
- [ ] `devcontainer --version` prints a version

> **Going native instead?** Install any Go release from [go.dev/dl](https://go.dev/dl/)
> (1.21 or newer), skip to task 1.3, and ignore container-related warnings from
> the checker.

## Task 1.2 — Describe the environment

Create a directory `slug` (your repository from now on) and add
`.devcontainer/devcontainer.json` that:

- uses the official Go dev container image,
- adds the GitHub CLI as a *feature*,
- downloads the module's toolchain and dependencies after the container is created.

- [ ] `devcontainer up --workspace-folder .` succeeds (add `--docker-path podman` for Podman)
- [ ] `devcontainer exec --workspace-folder . go version` prints a version

<details class="hint">
<summary>Hint 1 — the image</summary>

`mcr.microsoft.com/devcontainers/go:1-bookworm`. It also comes with common Go
tools such as `gopls`, the language server: run `ls "$(go env GOPATH)/bin"`
inside the container to see them.

</details>

<details class="solution">
<summary>Solution</summary>

`.devcontainer/devcontainer.json`:

```jsonc
{{#include ../../solutions/go/01-dev-environment/.devcontainer/devcontainer.json}}
```

```sh
mkdir slug && cd slug
mkdir .devcontainer
$EDITOR .devcontainer/devcontainer.json
devcontainer up --docker-path podman --workspace-folder .
devcontainer exec --docker-path podman --workspace-folder . bash
```

`go mod download` fails until task 1.3 creates `go.mod`. Create it first, or
rebuild the container afterwards.

</details>

## Task 1.3 — Pin the toolchain in go.mod

`go.mod` defines your *module*. Its path is the import path people will use.
It also carries two version lines:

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
variable or `go env -w`) disabled switching. `go env -u GOTOOLCHAIN` resets it.

</details>

<details class="solution">
<summary>Solution</summary>

```sh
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
then from the project root, inside the container:

```sh
shipwright-verify go 1
```

</div>

## Going further

- Read [Go Toolchains](https://go.dev/doc/toolchain) for the full story of
  `GOTOOLCHAIN`, `go` and `toolchain` lines.
- Try GitHub Codespaces or [DevPod](https://devpod.sh) with the same file.

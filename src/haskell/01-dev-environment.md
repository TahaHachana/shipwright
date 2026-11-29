# Stage 1 — Isolated dev environment

<div class="stage-goal">

**Goal:** a project directory with a dev container and a pinned GHC, so `cabal`
uses the same compiler for you, for CI, and for any contributor.

**Why it matters:** GHC versions differ in language features, warnings and the
versions of the libraries that ship with them (`base`, `text`…). "Works with my
GHC" is the Haskell version of "works on my machine".

</div>

Read [Isolated environments & dev containers](../common/devcontainers.md) first if
dev containers are new to you.

## Task 1.1 — Install the tools

Install a container engine (Podman or Docker) and the dev container CLI. Make
sure both work.

- [ ] `podman --version` (or `docker --version`) prints a version
- [ ] `devcontainer --version` prints a version

<details class="hint">
<summary>Hint 1</summary>

The CLI is an npm package: `npm install -g @devcontainers/cli`. If you don't
have Node.js and don't want it, [DevPod](https://devpod.sh) understands the same
files.

</details>

> **Going native instead?** Install [GHCup](https://www.haskell.org/ghcup/), skip
> to task 1.3, and ignore container-related warnings from the checker. You can
> still add the dev container for your contributors.

## Task 1.2 — Describe the environment

Create a directory `slug` for the project (this is your repository from now on)
and add `.devcontainer/devcontainer.json`. There is no official Haskell dev
container image, and you don't need one: the standard way to install Haskell is
[GHCup](https://www.haskell.org/ghcup/), and it works in any Linux container.
The file should:

- use a plain Debian image,
- add the GitHub CLI as a *feature* (you'll use `gh` in later stages),
- run a script after the container is created that installs GHCup, GHC and
  cabal,
- put GHCup's `~/.ghcup/bin` on the `PATH`.

- [ ] `devcontainer up --workspace-folder .` succeeds
- [ ] `devcontainer exec --workspace-folder . cabal --version` prints a version

<details class="hint">
<summary>Hint 1 — the image and the keys</summary>

`"image": "mcr.microsoft.com/devcontainers/base:bookworm"`, `"features"` with
`"ghcr.io/devcontainers/features/github-cli:1"`, and `"postCreateCommand"`
running a script you keep in `.devcontainer/`. Comments are allowed: the file
format is JSON with comments.

</details>

<details class="hint">
<summary>Hint 2 — installing GHCup without questions</summary>

GHCup's installer is interactive, but environment variables answer its
questions: `BOOTSTRAP_HASKELL_NONINTERACTIVE=1`, and
`BOOTSTRAP_HASKELL_MINIMAL=1` to install only `ghcup` itself. Then
`ghcup install ghc <version> --set` and `ghcup install cabal <version> --set`
install exactly the versions you want. GHC also needs a C toolchain and a few
libraries to link programs: `build-essential libffi-dev libgmp-dev
libncurses-dev zlib1g-dev`.

</details>

<details class="hint">
<summary>Hint 3 — using Podman</summary>

Add `--docker-path podman` to every `devcontainer` command. The CLI then sets up
rootless user mapping for you. See the
[Podman notes](../common/devcontainers.md#using-podman).

</details>

<details class="solution">
<summary>Solution</summary>

`.devcontainer/devcontainer.json`:

```jsonc
{{#include ../../solutions/haskell/01-dev-environment/.devcontainer/devcontainer.json}}
```

`.devcontainer/install-haskell.sh`:

```sh
{{#include ../../solutions/haskell/01-dev-environment/.devcontainer/install-haskell.sh}}
```

The script reads the GHC version from `cabal.project` (task 1.3), so the version
is written down in exactly one place. It also installs
[HLS](https://haskell-language-server.readthedocs.io), the language server that
Helix, Neovim and most other editors use for Haskell.

```sh
mkdir slug && cd slug
mkdir .devcontainer
$EDITOR .devcontainer/devcontainer.json .devcontainer/install-haskell.sh
devcontainer up --workspace-folder .          # add --docker-path podman for Podman
devcontainer exec --workspace-folder . bash
```

The first `up` takes a few minutes: GHC is a large download.

</details>

## Task 1.3 — Pin the compiler

GHCup installs GHC both as `ghc` (whichever version is "set") and under a
versioned name such as `ghc-9.10.3`. Create `cabal.project` at the project root
and tell cabal to always use the versioned one. cabal reads this file for every
command run in the directory, inside the container and on any machine with
GHCup, including CI.

- [ ] `cabal.project` has a `with-compiler` line naming an exact GHC version
- [ ] `ghc-9.10.3 --version` (or your version) works

<details class="hint">
<summary>Hint 1 — which version?</summary>

`ghcup list -t ghc` marks one version as `recommended`: the newest one whose
ecosystem (HLS, popular libraries) is ready. That is a better choice than the
very latest GHC, which libraries often don't support for a few months.

</details>

<details class="solution">
<summary>Solution</summary>

`cabal.project`:

```text
{{#include ../../solutions/haskell/01-dev-environment/cabal.project}}
```

There is no package yet, so cabal can't build anything in this directory. That
comes in the next stage. When you change the pin later, do it in its own commit
("Update GHC to 9.10.4"), so it's easy to spot if something breaks.

</details>

## Check your work

<div class="checkpoint">

Install the checker (see [How to use this book](../how-to-use.md#installing-the-checker)),
then from the project root, inside the container:

```sh
shipwright-verify haskell 1
```

</div>

## Going further

- Try [DevPod](https://devpod.sh) or GitHub Codespaces with the same file: no
  changes needed.
- Move the installation into a `Dockerfile` (`"build": { "dockerfile": ... }`),
  so it's cached in the image instead of running for every new container.
- Read about [Stack](https://docs.haskellstack.org), the other Haskell build
  tool: it pins GHC *and* every package with a Stackage snapshot in `stack.yaml`.

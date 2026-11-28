# Stage 1 — Isolated dev environment

<div class="stage-goal">

**Goal:** a dev container that gives every contributor the same compiler, CMake
and debugging tools.

**Why it matters:** C has no `rust-toolchain.toml` or `go.mod` toolchain line. The
compiler version comes from wherever the developer got it. Different GCC or
Clang versions warn differently, optimize differently and support different
features, so in C **the container image is your toolchain pin**.

</div>

Read [Isolated environments & dev containers](../common/devcontainers.md) first if
dev containers are new to you.

## Task 1.1 — Install the tools

Install a container engine (Podman or Docker) and the dev container CLI.

- [ ] `podman --version` (or `docker --version`) prints a version
- [ ] `devcontainer --version` prints a version

> **Going native instead?** You need a C11 compiler (GCC, Clang or MSVC), CMake
> 3.25 or newer, and [uv](https://docs.astral.sh/uv/). Skip to the checker, and
> ignore container-related warnings.

## Task 1.2 — Describe the environment

Create a directory `slug` (your repository from now on) and add
`.devcontainer/devcontainer.json` using the official C/C++ image on Debian 12,
with the GitHub CLI feature, and a `postCreateCommand` that installs a pinned
uv release (you'll need it in stage 7) and prints the toolchain versions.

- [ ] `devcontainer exec --workspace-folder . gcc --version` prints GCC 12
- [ ] `devcontainer exec --workspace-folder . cmake --version` prints 3.25

<details class="hint">
<summary>Hint 1 — which image?</summary>

`mcr.microsoft.com/devcontainers/cpp:1-bookworm`: Debian 12 with GCC 12,
Clang 14, CMake 3.25, gdb, valgrind, cppcheck and vcpkg. Pin the Debian
release in the tag. `cpp:1` alone moves to new distributions, and so to new
compilers.

</details>

<details class="hint">
<summary>Hint 2 — why uv in a C container?</summary>

clang-format's output changes between LLVM releases, so a team must agree on
one exact version. Both clang-format and clang-tidy are published on PyPI, and
`uvx --from clang-format==23.1.5 clang-format` runs exactly that version,
anywhere, without touching the system.

</details>

<details class="solution">
<summary>Solution</summary>

`.devcontainer/devcontainer.json`:

```jsonc
{{#include ../../solutions/c/01-dev-environment/.devcontainer/devcontainer.json}}
```

</details>

## Check your work

<div class="checkpoint">

Install the checker (see [How to use this book](../how-to-use.md#installing-the-checker)),
then from the project root, inside the container:

```sh
shipwright-verify c 1
```

</div>

## Going further

- The image also includes vcpkg (`$VCPKG_ROOT`). Skim
  [vcpkg's manifest mode](https://learn.microsoft.com/vcpkg/concepts/manifest-mode):
  it's the closest thing C has to `Cargo.toml` dependencies.

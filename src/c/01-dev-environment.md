# Stage 1 — Development environment

<div class="stage-goal">

**Goal:** a C compiler, CMake 3.25 or newer, uv and the GitHub CLI, installed
and working.

**Why it matters:** C has no `rust-toolchain.toml` or `go.mod` toolchain line.
The compiler version comes from wherever the developer got it, and different
GCC or Clang versions warn differently, optimize differently and support
different features. A C project can't pin *the* compiler, so it does the next
best thing: it declares the **oldest** tools it supports (stage 2), pins the
tools that must match exactly (stage 7), and builds with several compilers in
CI to prove it (stage 9).

</div>

Read [Isolated environments](../common/environments.md) first if toolchain
pinning is new to you.

## Task 1.1 — Install the tools

Install:

- a C11 compiler: GCC 12 or newer, or Clang 14 or newer (MSVC works too),
- CMake 3.25 or newer,
- [uv](https://docs.astral.sh/uv/), which you'll use in stage 7 to run exact
  versions of clang-format and clang-tidy,
- the [GitHub CLI](https://cli.github.com) (`gh`), which you'll use from stage 2 on.

- [ ] `cc --version` prints a version
- [ ] `cmake --version` prints 3.25 or newer
- [ ] `uv --version` and `gh --version` print versions

<details class="hint">
<summary>Hint 1 — Linux and macOS</summary>

On Debian or Ubuntu: `sudo apt install build-essential cmake gdb`. On Fedora:
`sudo dnf install gcc cmake gdb`. On macOS, `xcode-select --install` gives you
Clang, and Homebrew has `cmake`. If your distribution's CMake is too old,
`uv tool install cmake` installs a current one from PyPI.

</details>

<details class="hint">
<summary>Hint 2 — why uv in a C project?</summary>

clang-format's output changes between LLVM releases, so a team must agree on
one exact version. Both clang-format and clang-tidy are published on PyPI, and
`uvx --from clang-format==23.1.5 clang-format` runs exactly that version,
anywhere, without touching the system. Your distribution's clang-format is
whatever version it happens to ship.

</details>

<details class="hint">
<summary>Hint 3 — optional, but useful</summary>

[Valgrind](https://valgrind.org) and [cppcheck](https://cppcheck.sourceforge.io)
come up in stage 7's "Going further". `clangd`, the C language server most
editors use, is in your distribution's `clangd` or `clang-tools` package.

</details>

This stage creates no files: there's nothing to pin yet. Make the `slug`
directory for your repository and move on.

## Check your work

<div class="checkpoint">

Install the checker (see [How to use this book](../how-to-use.md#installing-the-checker)),
then from the project root:

```sh
shipwright-verify c 1
```

</div>

## Going further

- `cc -dM -E - </dev/null | grep __STDC_VERSION__` shows which C standard your
  compiler uses by default.
- Read about [vcpkg's manifest mode](https://learn.microsoft.com/vcpkg/concepts/manifest-mode):
  it's the closest thing C has to `Cargo.toml` dependencies.

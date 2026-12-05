# Isolated environments

## The problem

"Works on my machine" usually means one of these:

- a different compiler or interpreter version,
- a tool installed globally that the project silently relies on,
- a system library present on your laptop but not on CI or a contributor's machine.

For an open source project this matters twice. **New contributors** should get a
working setup in minutes, not an afternoon. And **you** will juggle many projects
with conflicting requirements.

The cure is a *declared* environment: the versions a project needs are written
down in files committed to the repository, and the tools that read those files
install them in a place that doesn't interfere with anything else.

## Toolchain managers

Most ecosystems have a **toolchain manager**: a small program that installs
compiler or interpreter versions side by side, and picks the right one for each
project from a file in the repository.

| Language | Manager | Pin file |
|----------|---------|----------|
| Rust | rustup | `rust-toolchain.toml` |
| Go | the `go` command itself | `toolchain` line in `go.mod` |
| Python | uv | `.python-version` |
| Haskell | GHCup + cabal | `with-compiler` in `cabal.project` |
| F# / .NET | the `dotnet` host | `global.json` |
| C / C++ | *(none)* | minimum versions in `CMakeLists.txt`, tested in CI |

The pin file does the important work. It's cheap, it's honoured by every
contributor's machine and by CI, and changing it is an ordinary, reviewable
commit ("Update Rust to 1.100"). Every track starts by installing its toolchain
manager and writing this file.

C and C++ are the exception: there is no per-project compiler pin. Those tracks
declare the *oldest* compiler and CMake they support instead, and let CI build
with several compilers to prove it.

## What a pin doesn't cover

A toolchain pin says nothing about the rest of the machine: system libraries,
global tools, the operating system. The book handles those in two ways:

- **Tools the project needs are pinned too**, through the ecosystem's own
  mechanism: rustup components, `uv` dev dependencies, .NET local tools,
  `uvx --from clang-format==…` for C and C++. The goal is that nothing important
  comes from "whatever happens to be installed".
- **CI is the clean room.** Every push builds the project from scratch on a
  fresh machine, with only what the repository declares. If you depend on
  something you forgot to write down, CI tells you (stage 9).

`CONTRIBUTING.md` (stage 8) then lists the few things a contributor installs by
hand: the toolchain manager, and anything the pin files can't fetch.

## Going further: whole-environment isolation

When a project needs more than a toolchain (a database, a cross-compiler, a
specific system library) you can declare the whole environment:

- **[Dev containers](https://containers.dev)**: a `.devcontainer/devcontainer.json`
  describing a container image, usable from the
  [command line](https://github.com/devcontainers/cli), Codespaces and most IDEs.
- **[Nix](https://nixos.org)** shells or flakes: every tool and library pinned
  to an exact build, without containers.
- A plain **Containerfile** and `podman run`, for one-off builds.

They're useful, but they add a second thing to maintain and another tool for
contributors to learn, so this book sticks to toolchain managers. Add one of
these later if your project needs it, and keep the language's own pin file
anyway: it's what CI and native contributors read.

## Your editor

Any editor works. Language servers (rust-analyzer, gopls, HLS, …) come from the
same toolchain manager as the compiler, so they always match the pinned version:
each track's first stage says how to install it.

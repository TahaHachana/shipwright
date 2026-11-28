# C track

In this track you build `slug` in C and ship it: a library other C (and C++)
projects can find with `find_package` or `pkg-config`, a CLI with a manual page,
CI across GCC, Clang and MSVC with sanitizers, source and binary releases, and a
maintenance routine.

C is the track where the ecosystem gives you the least. There's no standard
package manager, test framework, formatter configuration or even argument parser.
The conventions exist, but you assemble them yourself. That makes this track
the best one for understanding what the tools in other languages do for you.

## Before you start

You should be comfortable with C: pointers, `malloc`/`free`, strings as
NUL-terminated `char` arrays, structs, and header files. If not,
[*Modern C*](https://gustedt.gitlabpages.inria.fr/modern-c/) (free online) is
excellent.

You need git, a GitHub account, and either a container engine with the dev
container CLI (see [the background chapter](../common/devcontainers.md)) or a C
compiler with CMake 3.25+ installed natively, plus
[uv](https://docs.astral.sh/uv/) to run pinned versions of clang-format and
clang-tidy.

## The ecosystem at a glance

| Concern | C tool |
|---------|--------|
| Toolchain pin | the dev container image (there's no per-project compiler pin) |
| Build system | [CMake](https://cmake.org) (alternatives: Meson, Make, Autotools) |
| Configurations | `CMakePresets.json` |
| Dependencies | `FetchContent` from source, or system packages / [vcpkg](https://vcpkg.io) / [Conan](https://conan.io) via `find_package` |
| Tests | [CTest](https://cmake.org/cmake/help/latest/manual/ctest.1.html), plus your own assertions (or Unity, cmocka, Criterion) |
| Formatter / linter | clang-format / clang-tidy, pinned through `uvx` |
| Runtime checks | AddressSanitizer, UndefinedBehaviorSanitizer |
| API docs | Doxygen comments in headers, man pages |
| "Publishing" | install rules: CMake package config, pkg-config, source tarballs |

## Stages

| # | Stage | You will learn |
|---|-------|----------------|
| 1 | [Isolated dev environment](01-dev-environment.md) | the container as your toolchain pin |
| 2 | [Git repository & project layout](02-project-init.md) | CMake targets, `include/` and `src/`, one source of truth for the version |
| 3 | [The library](03-library.md) | a C API: status codes, explicit ownership, public vs. internal headers |
| 4 | [Tests](04-unit-tests.md) | CTest, a minimal harness, generating C from JSON with CMake |
| 5 | [Using libraries](05-dependencies.md) | FetchContent with hashes, UTF-8, keeping third-party code separate |
| 6 | [The CLI & integration tests](06-cli.md) | portable argument parsing, exit codes, SIGPIPE, CTest-driven CLI tests |
| 7 | [Code quality](07-code-quality.md) | presets, warnings, sanitizers, pinned clang-format and clang-tidy |
| 8 | [Documentation & community files](08-docs.md) | README, man page, CHANGELOG, CONTRIBUTING |
| 9 | [Continuous integration](09-ci.md) | GCC, Clang and MSVC, sanitizers, the oldest CMake |
| 10 | [Packaging & publishing](10-publishing.md) | install, export, `find_package`, pkg-config, shared libraries and ABI |
| 11 | [Releasing](11-release.md) | source tarballs, binary install trees, checksums |
| 12 | [Maintenance](12-maintenance.md) | updating fetched dependencies by hand, templates, the release loop |

The reference solution for each stage is in
[`solutions/c/`](https://github.com/TahaHachana/shipwright/tree/main/solutions/c).
Compare snapshots with `diff -r` to see exactly what a stage changes.

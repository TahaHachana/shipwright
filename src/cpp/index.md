# C++ track

In this track you build `slug` in C++ and ship it: a library with an idiomatic
C++20 API, dependencies from **vcpkg** (including one you package yourself), a
CLI, CI across GCC, Clang and MSVC, a vcpkg port of your own library, and a
maintenance routine.

It builds on the [C track](../c/index.md): CMake, presets, sanitizers, pinned
clang tools and install rules work the same way, and the C++ pages refer to it
rather than repeating it. Doing the C track first helps, but isn't required.
What's new here is what's specific to C++: API design with value types and
exceptions, a real package manager, and the ABI questions that make C++
libraries harder to ship than C ones.

## Before you start

You should be comfortable with modern C++: classes, references, `std::string`
and `std::string_view`, `std::optional`, exceptions, and namespaces. If not,
[A Tour of C++](https://www.stroustrup.com/tour3.html) is the right length.

You need git, a GitHub account, and either a container engine with the dev
container CLI or a C++20 compiler with CMake 3.25+ natively, plus
[vcpkg](https://vcpkg.io) and [uv](https://docs.astral.sh/uv/).

## The ecosystem at a glance

| Concern | C++ tool |
|---------|----------|
| Toolchain pin | the dev container image |
| Build system | CMake (alternatives: Meson, Bazel) |
| Package manager | [vcpkg](https://vcpkg.io) in manifest mode (alternative: [Conan](https://conan.io)) |
| Manifest / lock | `vcpkg.json` with a `builtin-baseline` commit |
| Tests | [Catch2](https://github.com/catchorg/Catch2) with CTest (alternatives: GoogleTest, doctest) |
| CLI parsing | [CLI11](https://github.com/CLIUtils/CLI11) |
| Formatter / linter | clang-format / clang-tidy, pinned through `uvx` |
| Distribution | CMake packages, a vcpkg (or Conan) port, source and binary releases |

## Stages

| # | Stage | You will learn |
|---|-------|----------------|
| 1 | [Isolated dev environment](01-dev-environment.md) | the container as toolchain pin, vcpkg inside it |
| 2 | [Git repository & project layout](02-project-init.md) | CMake targets for C++20 |
| 3 | [The library](03-library.md) | value types, `string_view`, exceptions, a fluent `Options` |
| 4 | [Tests](04-unit-tests.md) | Catch2, generators, `catch_discover_tests` |
| 5 | [Using libraries](05-dependencies.md) | vcpkg manifest mode, baselines, writing an overlay port, `extern "C"` |
| 6 | [The CLI & integration tests](06-cli.md) | CLI11, mapping exit codes, CTest-driven CLI tests |
| 7 | [Code quality](07-code-quality.md) | presets with vcpkg, C++ warnings, clang-tidy's C++ checks |
| 8 | [Documentation & community files](08-docs.md) | README, man page, CHANGELOG, CONTRIBUTING |
| 9 | [Continuous integration](09-ci.md) | vcpkg in CI, GCC/Clang/MSVC, sanitizers |
| 10 | [Packaging & publishing](10-publishing.md) | exported classes, `find_dependency`, a vcpkg port of slug |
| 11 | [Releasing](11-release.md) | install components, source and CLI releases |
| 12 | [Maintenance](12-maintenance.md) | Dependabot for vcpkg, CLI11 environment variables (and their trap) |

The reference solution for each stage is in
[`solutions/cpp/`](https://github.com/TahaHachana/shipwright/tree/main/solutions/cpp).

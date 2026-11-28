# Contributing to slug

Thanks for taking the time to contribute! Bug reports, documentation fixes and
code are all welcome.

## Reporting bugs and asking for features

Open an issue. For bugs, include the exact input, the command or code you ran,
what you expected and what you got, plus `slug --version`, your OS, compiler
and CMake versions.

## Development setup

The easiest way to get the right tools is the dev container:

```sh
devcontainer up --workspace-folder .
devcontainer exec --workspace-folder . bash
```

Otherwise you need a C++20 compiler, CMake 3.25+, [vcpkg](https://vcpkg.io)
(with `VCPKG_ROOT` set) and [uv](https://docs.astral.sh/uv/) (to run pinned
versions of clang-format and clang-tidy). Then enable the git hooks once:

```sh
git config core.hooksPath .githooks
```

## Building and testing

```sh
cmake --workflow --preset dev      # configure, build (warnings are errors), test
cmake --preset asan && cmake --build --preset asan && ctest --preset asan
```

The first configure builds the dependencies with vcpkg; later ones reuse its
binary cache.

## Before you open a pull request

```sh
uvx --from clang-format==23.1.5 clang-format -i include/slug/*.hpp src/*.cpp src/*.hpp cli/*.cpp tests/*.cpp
uvx --from clang-tidy==23.1.4 clang-tidy -p build/dev src/slug.cpp cli/main.cpp
ctest --preset dev
```

- Keep pull requests focused: one fix or feature per PR.
- Add tests: Catch2 tests in `tests/`, CLI tests with `cli_test()` in
  `tests/CMakeLists.txt`.
- New dependencies go in `vcpkg.json`; don't vendor code.
- Add a line under `## [Unreleased]` in `CHANGELOG.md` for user-visible changes.
- Write commit messages in the imperative mood: "Add --max option", not "Added…".

## Updating dependencies

Dependabot moves `builtin-baseline` in `vcpkg.json` (Catch2, CLI11). The
overlay port `ports/anyascii` is ours: when anyascii publishes a release,
update `REF` and `SHA512` in its `portfile.cmake` and `version` in its
`vcpkg.json`, in one commit. vcpkg prints the right SHA512 if you set it to 0.

## Changing the slug rules

The expected behaviour is defined by the shared test vectors in
`tests/data/vectors.json`. If you change a rule, change the vectors in the same
pull request and explain why.

## License

By contributing, you agree that your contributions will be licensed under the
MIT license.

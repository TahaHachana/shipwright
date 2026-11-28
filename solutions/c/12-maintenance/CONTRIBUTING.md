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

Otherwise you need a C11 compiler, CMake 3.25 or later and
[uv](https://docs.astral.sh/uv/) (to run pinned versions of clang-format and
clang-tidy). Then enable the git hooks once:

```sh
git config core.hooksPath .githooks
```

## Building and testing

```sh
cmake --workflow --preset dev      # configure, build (warnings are errors), test
cmake --preset asan && cmake --build --preset asan && ctest --preset asan
```

## Before you open a pull request

```sh
uvx --from clang-format==23.1.5 clang-format -i src/*.c src/*.h include/slug/*.h cli/*.c tests/*.c
uvx --from clang-tidy==23.1.4 clang-tidy -p build/dev src/slug.c cli/main.c
ctest --preset dev
```

- Keep pull requests focused: one fix or feature per PR.
- Add tests for any behaviour you change: unit tests in `tests/test_slug.c`,
  CLI tests with `cli_test()` in `tests/CMakeLists.txt`.
- Every allocation needs a matching free; run the `asan` preset.
- Add a line under `## [Unreleased]` in `CHANGELOG.md` for user-visible changes.
- Write commit messages in the imperative mood: "Add --max option", not "Added…".

## Updating anyascii

Dependabot can't see dependencies fetched with FetchContent. When anyascii
publishes a release, update the URL and the SHA-256 in `CMakeLists.txt` in the
same commit:

```sh
curl -fsSL -o anyascii.tar.gz https://github.com/anyascii/anyascii/archive/refs/tags/<tag>.tar.gz
sha256sum anyascii.tar.gz
```

## Changing the slug rules

The expected behaviour is defined by the shared test vectors in
`tests/data/vectors.json`. If you change a rule, change the vectors in the same
pull request and explain why.

## License

By contributing, you agree that your contributions will be licensed under the
MIT license.

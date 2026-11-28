# C++ track (coming soon)

This track is planned but not written yet. It will build the same
[`slug` project](../spec/slug.md) as every other track, through the same twelve
stages, the C++ way.

| # | Stage | What it will cover in C++ |
|---|-------|------------------------------|
| 1 | Isolated environment | dev container with GCC/Clang, CMake, Ninja; `CMakePresets.json` |
| 2 | Repository & layout | modern CMake targets, `include/<project>/`, `src/`, `tests/` |
| 3 | Library | value types, `std::string_view`, `std::expected` or exceptions for errors |
| 4 | Unit tests | [GoogleTest](https://google.github.io/googletest/) or [Catch2](https://github.com/catchorg/Catch2) with CTest |
| 5 | Using libraries | [vcpkg](https://vcpkg.io) manifests or [Conan](https://conan.io); CMake `find_package` / `FetchContent` |
| 6 | CLI & integration tests | [CLI11](https://github.com/CLIUtils/CLI11), end-to-end tests via CTest |
| 7 | Code quality | `clang-format`, `clang-tidy`, sanitizers, C++ standard and compiler minimums |
| 8 | Docs & community | Doxygen, the usual community files |
| 9 | CI | GitHub Actions matrix over compilers and OSes, vcpkg binary caching |
| 10 | Packaging | CMake install/export, a vcpkg port or Conan recipe |
| 11 | Release | source archives, binaries, ABI considerations |
| 12 | Maintenance | Dependabot for Actions, keeping the vcpkg baseline current |

Until then, the [Rust track](../rust/index.md) shows the complete format, and the
[ecosystem cheat sheet](../appendix/ecosystem-matrix.md) compares the tools.

**Want to help write it?** See [Contributing a track](../appendix/contributing.md).

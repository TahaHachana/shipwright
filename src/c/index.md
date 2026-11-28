# C track (coming soon)

This track is planned but not written yet. It will build the same
[`slug` project](../spec/slug.md) as every other track, through the same twelve
stages, the C way.

| # | Stage | What it will cover in C |
|---|-------|------------------------------|
| 1 | Isolated environment | dev container with GCC/Clang, CMake and Ninja; pinned compiler version |
| 2 | Repository & layout | `include/`, `src/`, `tests/`, `CMakeLists.txt`; static and shared library targets |
| 3 | Library | a header-only public API, opaque structs, explicit memory ownership, error codes |
| 4 | Unit tests | CTest with a small framework (e.g. [Unity](https://www.throwtheswitch.org/unity) or [cmocka](https://cmocka.org)); sanitizers (ASan/UBSan) |
| 5 | Using libraries | system packages and `pkg-config` vs. [vcpkg](https://vcpkg.io)/[Conan](https://conan.io); transliteration via ICU or a hand-written table |
| 6 | CLI & integration tests | `getopt_long`, exit codes, shell- or CTest-driven end-to-end tests |
| 7 | Code quality | `clang-format`, `clang-tidy`, `-Wall -Wextra -Werror`, C standard as "MSRV" |
| 8 | Docs & community | Doxygen, man page, the usual community files |
| 9 | CI | GitHub Actions on Linux/macOS/Windows (MSVC!), sanitizer job |
| 10 | Packaging | CMake `install()` + package config files, `pkg-config` `.pc` file, a vcpkg port |
| 11 | Release | source tarballs, SOVERSION and ABI compatibility, binaries |
| 12 | Maintenance | Dependabot for Actions, ABI checks with `abi-compliance-checker` |

Until then, the [Rust track](../rust/index.md) shows the complete format, and the
[ecosystem cheat sheet](../appendix/ecosystem-matrix.md) compares the tools.

**Want to help write it?** See [Contributing a track](../appendix/contributing.md).

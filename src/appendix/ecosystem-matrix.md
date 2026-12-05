# Ecosystem cheat sheet

The same concerns, eight communities. Tools in *italics* are common alternatives.

## Environment and build

| | Toolchain pin | Build / package tool | Manifest | Lockfile |
|---|---|---|---|---|
| **Rust** | `rust-toolchain.toml` (rustup) | cargo | `Cargo.toml` | `Cargo.lock` |
| **C** | none *(minimum versions + CI matrix)* | CMake *(Meson, Make)* | `CMakeLists.txt` | *(vcpkg/Conan lockfiles)* |
| **C++** | none *(minimum versions + CI matrix)* | CMake *(Meson, Bazel)* | `CMakeLists.txt`, `vcpkg.json` | vcpkg baseline / `conan.lock` |
| **Go** | `go` / `toolchain` lines in `go.mod` | go | `go.mod` | `go.sum` (checksums) |
| **Haskell** | GHCup + `with-compiler` | cabal *(stack)* | `*.cabal`, `cabal.project` | `index-state` / `cabal.project.freeze` *(stack.yaml.lock)* |
| **F#** | `global.json` | dotnet | `*.fsproj` | `packages.lock.json` |
| **Python** | `.python-version` (uv) | uv *(pip, poetry, hatch)* | `pyproject.toml` | `uv.lock` |
| **V** | pinned V commit/release | v | `v.mod` | — |

## Quality and tests

| | Formatter | Linter | Test framework | Doc tool |
|---|---|---|---|---|
| **Rust** | rustfmt | clippy | built in (`cargo test`) | rustdoc |
| **C** | clang-format | clang-tidy, compiler warnings | *(Unity, cmocka, Criterion)* + CTest | Doxygen |
| **C++** | clang-format | clang-tidy | GoogleTest *(Catch2, doctest)* + CTest | Doxygen |
| **Go** | gofmt | go vet, golangci-lint | built in (`go test`) | go doc / pkg.go.dev |
| **Haskell** | ormolu *(fourmolu)* | HLint, GHC warnings | hspec *(tasty)*, QuickCheck, doctest-parallel | Haddock |
| **F#** | Fantomas | FSharpLint, analyzers | Expecto *(xUnit)*, FsCheck | fsdocs |
| **Python** | ruff format *(black)* | ruff, mypy *(pyright)* | pytest | Sphinx *(MkDocs)* |
| **V** | v fmt | v vet | built in (`v test`) | v doc |

## Distribution

| | Registry | Publish command | Versioning | Release helpers |
|---|---|---|---|---|
| **Rust** | crates.io | `cargo publish` | SemVer (0.x: minor = breaking) | release-plz, cargo-dist |
| **C** | distro packages, vcpkg, Conan Center | port / recipe PR | SemVer + SOVERSION | — |
| **C++** | vcpkg, Conan Center | port / recipe PR | SemVer + ABI | — |
| **Go** | module proxy (proxy.golang.org) | `git push --tags` | SemVer, `/vN` import paths | GoReleaser |
| **Haskell** | Hackage (package candidates to practice) | `cabal upload --publish` | PVP (`A.B.C.D`, `A.B` = major) | — |
| **F#** | NuGet.org | `dotnet nuget push` | SemVer | — |
| **Python** | PyPI (TestPyPI to practice) | `uv publish` / trusted publishing | PEP 440 (≈ SemVer) | release-please |
| **V** | VPM | register the git repo on vpm.vlang.io | SemVer | — |

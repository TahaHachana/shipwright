# Stage 5 — Using libraries

<div class="stage-goal">

**Goal:** dependencies from **vcpkg** in manifest mode, pinned by a baseline:
Catch2 from vcpkg's registry, and anyascii, which isn't in the registry,
through an **overlay port** you write. Then pass the full spec.

**Why it matters:** C++ finally has package managers, and most real projects use
one. But sooner or later you need a library nobody has packaged, and you'll write
the package yourself. Doing that once teaches you how the whole system works.

</div>

## Task 5.1 — Get vcpkg

In the dev container, the image's vcpkg is as old as the image. Update
`postCreateCommand` to clone a fresh vcpkg into `~/.local/share/vcpkg`, and set
`VCPKG_ROOT` to it with `containerEnv`. Natively:

```sh
git clone https://github.com/microsoft/vcpkg ~/.local/share/vcpkg
~/.local/share/vcpkg/bootstrap-vcpkg.sh -disableMetrics
export VCPKG_ROOT=~/.local/share/vcpkg
```

- [ ] `$VCPKG_ROOT/vcpkg --version` works

## Task 5.2 — A manifest with a baseline

Create `vcpkg.json` listing your dependencies, with a `builtin-baseline`: the
vcpkg commit whose package versions you build against. Then configure with
vcpkg's toolchain file, which installs everything automatically:

```sh
cmake -S . -B build -DCMAKE_TOOLCHAIN_FILE=$VCPKG_ROOT/scripts/buildsystems/vcpkg.cmake
```

- [ ] the first configure builds Catch2, and later ones restore it from vcpkg's binary cache

<details class="hint">
<summary>Hint 1 — what the baseline does</summary>

vcpkg's registry is a git repository. The baseline commit fixes the version of
*every* package, like a lockfile for the whole registry. Use the commit you
cloned: `git -C $VCPKG_ROOT rev-parse HEAD`. Upgrading means moving the baseline,
reviewed in one pull request.

</details>

## Task 5.3 — Catch2 from vcpkg

Replace the `FetchContent` block with `find_package(Catch2 3 CONFIG REQUIRED)`.
Nothing else changes: imported targets look the same whoever provides them.

## Task 5.4 — An overlay port for anyascii

anyascii isn't in vcpkg's registry. Write a port in `ports/anyascii/`
(`vcpkg.json` + `portfile.cmake`) and point your manifest at it with
`"vcpkg-configuration": { "overlay-ports": ["./ports"] }`. The port must:

- download the `0.3.3` release with `vcpkg_from_github`, verified by **SHA512**,
- build only the C library, statically, and install it as a CMake package
  `anyascii::anyascii`.

- [ ] `find_package(anyascii CONFIG REQUIRED)` works in your CMakeLists

<details class="hint">
<summary>Hint 1 — upstream's build file won't do</summary>

`impl/c/CMakeLists.txt` builds extra programs, installs nothing, and needs CMake <
3.5 compatibility, which CMake 4 removed. Ship your own `CMakeLists.txt` in the
port directory and copy it over upstream's in `portfile.cmake` before configuring.

</details>

<details class="hint">
<summary>Hint 2 — the SHA512</summary>

Put `SHA512 0` first: vcpkg downloads the archive, fails, and prints the actual
hash to paste in. `vcpkg_check_linkage(ONLY_STATIC_LIBRARY)` makes sense because
anyascii marks no symbols for export, so a Windows DLL would be empty.

</details>

<details class="solution">
<summary>Solution for 5.2–5.4</summary>

`vcpkg.json`:

```json
{{#include ../../solutions/cpp/05-dependencies/vcpkg.json}}
```

`ports/anyascii/portfile.cmake`:

```cmake
{{#include ../../solutions/cpp/05-dependencies/ports/anyascii/portfile.cmake}}
```

`ports/anyascii/CMakeLists.txt`:

```cmake
{{#include ../../solutions/cpp/05-dependencies/ports/anyascii/CMakeLists.txt}}
```

`ports/anyascii/vcpkg.json`:

```json
{{#include ../../solutions/cpp/05-dependencies/ports/anyascii/vcpkg.json}}
```

</details>

## Task 5.5 — Call C from C++, decode UTF-8

Link `anyascii::anyascii` privately, decode the UTF-8 input (as in
[the C track](../c/05-dependencies.md#task-54--decode-utf-8-transliterate)), and
transliterate each non-ASCII code point. Remove the Unicode skip from the tests.

- [ ] all spec vectors pass, and malformed UTF-8 is treated like punctuation

<details class="hint">
<summary>Hint 1 — the link error you'll get</summary>

`undefined reference to anyascii(unsigned int, char const**)`: C++ looked for a
*mangled* name, but anyascii is C. Its header doesn't say so (no `extern "C"`
guard), so wrap the include yourself: `extern "C" { #include <anyascii.h> }`.

</details>

<details class="solution">
<summary>Solution</summary>

`src/slug.cpp`:

```cpp
{{#include ../../solutions/cpp/05-dependencies/src/slug.cpp}}
```

```sh
cmake --build build && ctest --test-dir build
git add -A && git commit -m "Get dependencies from vcpkg; transliterate with anyascii"
```

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify cpp 5
```

</div>

## Going further

- Try [Conan 2](https://docs.conan.io/2/) for the same dependencies (`uvx conan`):
  a `conanfile.txt` and its CMake toolchain.
- vcpkg *features* make dependencies optional: a `tests` feature could pull in
  Catch2 only when the tests are built.

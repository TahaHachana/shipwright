# Stage 10 — Packaging & publishing

<div class="stage-goal">

**Goal:** an installable CMake package that pulls in its own dependency, a shared
library that exports exactly its API (classes and exceptions included), and a
**vcpkg port of slug**, the form in which C++ libraries are usually published.

**Why it matters:** C++ has no central registry either, but vcpkg's and Conan's
registries play that role. A library that's easy to port, with clean install rules,
exported targets and declared dependencies, is a library people can use.

</div>

Start from [the C track's stage 10](../c/10-publishing.md) (install rules, export,
`slugConfig.cmake`, SOVERSION, visibility). What's specific to C++:

## Task 10.1 — Export classes, not just functions

Mark `Options` and `InvalidSeparator` with `SLUG_EXPORT` (on the class), and the
free functions too. Build with `-DBUILD_SHARED_LIBS=ON` and look at
`nm -DC --defined-only libslug.so`.

- [ ] the exports are slug's functions and members, plus `typeinfo` and `vtable` for `InvalidSeparator`

<details class="hint">
<summary>Hint 1 — why typeinfo matters</summary>

`catch (const slug::InvalidSeparator &)` in a program matches by comparing type
information. If the library doesn't export it, an exception thrown inside
libslug may not be caught by type outside it. Exporting the whole class exports
its vtable and typeinfo.

</details>

<details class="hint">
<summary>Hint 2 — a leaked symbol, again</summary>

`anyascii` shows up in the exports. vcpkg built it as a static library with
default visibility, and it got linked into libslug.so. The port is yours: set
`C_VISIBILITY_PRESET hidden` in its CMakeLists.txt. vcpkg notices the changed port
and rebuilds it.

</details>

## Task 10.2 — Declare your dependency

A static libslug needs anyascii at link time, so the CMake package must find it
for its users: `find_dependency(anyascii CONFIG)` in `slugConfig.cmake.in`.

- [ ] a separate project builds against your install with
      `-DCMAKE_PREFIX_PATH="<your prefix>;<vcpkg_installed/triplet>"`

<details class="solution">
<summary>Solution for 10.1 and 10.2</summary>

`CMakeLists.txt`:

```cmake
{{#include ../../solutions/cpp/10-publishing/CMakeLists.txt}}
```

`cmake/slugConfig.cmake.in`:

```cmake
{{#include ../../solutions/cpp/10-publishing/cmake/slugConfig.cmake.in}}
```

Install *components* (`dev` and `cli`) let stage 11 package just the program.

</details>

## Task 10.3 — A vcpkg port of slug

Write `ports/slug/` (`vcpkg.json` + `portfile.cmake`), the port you would submit to
[microsoft/vcpkg](https://github.com/microsoft/vcpkg) after releasing. It builds
just the library (`-DSLUG_BUILD_CLI=OFF`, so no CLI11) from your GitHub tag, and
depends on `anyascii`.

<details class="solution">
<summary>Solution</summary>

`ports/slug/portfile.cmake`:

```cmake
{{#include ../../solutions/cpp/10-publishing/ports/slug/portfile.cmake}}
```

`ports/slug/vcpkg.json`:

```json
{{#include ../../solutions/cpp/10-publishing/ports/slug/vcpkg.json}}
```

</details>

## Task 10.4 — Be your own first user

Create a project `blog_permalinks` whose `vcpkg.json` depends on `slug`. Until
v0.1.0 is tagged, give it its own overlay port that builds from your local
checkout. Build it twice: with the default (static) triplet, and with
`-DVCPKG_TARGET_TRIPLET=x64-linux-dynamic`. Check that it catches an
`InvalidSeparator` thrown inside the library.

- [ ] both builds print the permalinks and `caught: invalid separator 'x'…`
- [ ] `ldd` shows `libslug.so.0.1` for the dynamic build

<details class="solution">
<summary>Solution</summary>

`vcpkg.json`:

```json
{{#include ../../solutions/cpp/consumer/vcpkg.json}}
```

`ports/slug/portfile.cmake` (local source):

```cmake
{{#include ../../solutions/cpp/consumer/ports/slug/portfile.cmake}}
```

`main.cpp`:

```cpp
{{#include ../../solutions/cpp/consumer/main.cpp}}
```

</details>

## Check your work

<div class="checkpoint">

```sh
git add -A && git commit -m "Add install rules, CMake package and vcpkg port"
shipwright-verify cpp 10
```

</div>

## Going further

- C++ ABIs are fragile: `[abi:cxx11]` in the symbol of `slugify` is libstdc++'s
  marker for its `std::string` ABI. Read about the
  [libstdc++ dual ABI](https://gcc.gnu.org/onlinedocs/libstdc++/manual/using_dual_abi.html)
  and the [pImpl idiom](https://en.cppreference.com/w/cpp/language/pimpl) for
  stable class layouts.
- Write a Conan recipe for slug too.

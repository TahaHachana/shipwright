# Stage 7 — Code quality

<div class="stage-goal">

**Goal:** strict C++ warnings on your code only, presets that bring in vcpkg's
toolchain, sanitizer builds, pinned clang-format and clang-tidy with C++ checks,
and a pre-commit hook.

**Why it matters:** the same as in C, plus C++'s own traps: slicing, implicit
conversions, missing `virtual` destructors, old-style casts. The compiler and
clang-tidy know them all.

</div>

Follow [the C track's stage 7](../c/07-code-quality.md), with these differences.

## Task 7.1 — C++ warnings

Add `-Wnon-virtual-dtor -Wold-style-cast -Woverloaded-virtual -Wnull-dereference`
to the GCC/Clang list, and `/permissive-` (strict standard conformance) for MSVC.

<details class="solution">
<summary>Solution</summary>

```cmake
{{#include ../../solutions/cpp/07-code-quality/CMakeLists.txt:17:32}}
```

</details>

## Task 7.2 — Presets with vcpkg

A hidden `base` preset sets `"toolchainFile": "$env{VCPKG_ROOT}/scripts/buildsystems/vcpkg.cmake"`,
and dev, asan and release inherit it, so `cmake --preset dev` handles dependencies
by itself.

- [ ] `cmake --workflow --preset dev` configures, builds and tests

<details class="solution">
<summary>Solution</summary>

`CMakePresets.json`:

```json
{{#include ../../solutions/cpp/07-code-quality/CMakePresets.json}}
```

</details>

## Task 7.3 — clang-tidy for C++

Add the C++ groups `cppcoreguidelines-*`, `modernize-*` and `performance-*`. As in
C, fix what's real and disable what isn't, with a reason. C++ needs far fewer
exceptions than C did.

<details class="hint">
<summary>Hint 1 — what it will say</summary>

Unchecked `operator[]` (yours are checked on the line before), `#pragma once`
"portability" (every compiler you support has it), an ignored `std::signal`
result (cast it to `void`), and `argv` that "could be const" (`main`'s signature
is fixed: a `NOLINTNEXTLINE` with a reason is right).

</details>

<details class="solution">
<summary>Solution</summary>

`.clang-tidy`:

```yaml
{{#include ../../solutions/cpp/07-code-quality/.clang-tidy}}
```

</details>

## Task 7.4 — Hook

Same hook as in C, with the C++ file patterns.

## Check your work

<div class="checkpoint">

```sh
git add -A && git commit -m "Add presets, sanitizers, clang-format and clang-tidy"
shipwright-verify cpp 7
```

</div>

# Stage 2 — Git repository & project layout

<div class="stage-goal">

**Goal:** a git repository with a CMake project that builds a C++20 library and a
`slug` program, a license and a README, pushed to GitHub.

**Why it matters:** the target-based CMake you set up here is what other C++
projects, and package managers, will consume in stage 10.

</div>

Follow [the C track's stage 2](../c/02-project-init.md), with these differences:

- `project(slug ... LANGUAGES CXX)`, and `target_compile_features(slug PUBLIC cxx_std_20)`
  with `CXX_EXTENSIONS OFF`,
- the public header is `include/slug/slug.hpp`, with `#pragma once` and everything in
  `namespace slug`,
- sources are `src/slug.cpp` and `cli/main.cpp`.

- [ ] `cmake -S . -B build && cmake --build build && ./build/slug` runs
- [ ] `git remote get-url origin` points to your repository

<details class="solution">
<summary>Solution</summary>

`CMakeLists.txt`:

```cmake
{{#include ../../solutions/cpp/02-project-init/CMakeLists.txt}}
```

`include/slug/slug.hpp`:

```cpp
{{#include ../../solutions/cpp/02-project-init/include/slug/slug.hpp}}
```

`version()` returns a `std::string_view` over a string literal: no allocation,
and safe to keep, because literals live as long as the program.

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify cpp 2
```

</div>

# Stage 1 — Development environment

<div class="stage-goal">

**Goal:** a C++20 compiler, CMake 3.25 or newer, uv and the GitHub CLI,
installed and working.

**Why it matters:** as in C, there's no per-project compiler pin in C++.
Compiler differences are even larger in C++: standard library versions decide
which C++20 features exist at all. The project declares the oldest compilers it
supports, and CI proves it.

</div>

This stage is the same as [the C track's](../c/01-dev-environment.md): do its
tasks, reading "C++" for "C". You need GCC 12 or newer, or Clang 14 or newer
(MSVC 2022 works too). vcpkg comes in stage 5.

- [ ] `c++ --version` prints a version
- [ ] `cmake --version` prints 3.25 or newer
- [ ] `uv --version` and `gh --version` print versions

<details class="hint">
<summary>Hint 1 — GCC 12 and C++20</summary>

GCC 12's standard library has most of C++20 but not `std::format` (GCC 13).
That's the kind of fact a minimum compiler version makes explicit: this track
avoids `std::format`, and CI checks that the code builds where your users are.

</details>

## Check your work

<div class="checkpoint">

Install the checker (see [How to use this book](../how-to-use.md#installing-the-checker)),
then from the project root:

```sh
shipwright-verify cpp 1
```

</div>

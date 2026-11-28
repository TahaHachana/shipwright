# Stage 1 — Isolated dev environment

<div class="stage-goal">

**Goal:** a dev container that gives every contributor the same compilers, CMake,
debugging tools and package manager.

**Why it matters:** as in C, there's no per-project compiler pin in C++, so
**the container image is your toolchain pin**. Compiler differences are even
larger in C++: standard library versions decide which C++20 features exist at
all.

</div>

This stage is the same as [the C track's](../c/01-dev-environment.md): do its tasks,
reading "C++" for "C". The official image `mcr.microsoft.com/devcontainers/cpp:1-bookworm`
gives you GCC 12 and Clang 14, CMake 3.25, and vcpkg in `$VCPKG_ROOT`.

- [ ] `devcontainer exec --workspace-folder . g++ --version` prints GCC 12
- [ ] `devcontainer exec --workspace-folder . cmake --version` prints 3.25

<details class="hint">
<summary>Hint 1 — GCC 12 and C++20</summary>

GCC 12's standard library has most of C++20 but not `std::format` (GCC 13).
That's the kind of fact a toolchain pin makes explicit: this track avoids
`std::format`, and CI checks that the code builds where your users are.

</details>

<details class="solution">
<summary>Solution</summary>

`.devcontainer/devcontainer.json`:

```jsonc
{{#include ../../solutions/cpp/01-dev-environment/.devcontainer/devcontainer.json}}
```

Stage 5 changes `postCreateCommand` to install a fresh vcpkg.

</details>

## Check your work

<div class="checkpoint">

Install the checker (see [How to use this book](../how-to-use.md#installing-the-checker)),
then from the project root, inside the container:

```sh
shipwright-verify cpp 1
```

</div>

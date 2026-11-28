# Stage 2 — Git repository & project layout

<div class="stage-goal">

**Goal:** a git repository with a CMake project that builds a library and a
`slug` program, a license and a README, pushed to GitHub.

**Why it matters:** in C, the build system *is* the project definition, so
modern CMake practice matters from the first line. Targets with usage
requirements make your library easy to consume. Global flags and hand-written
paths make it painful.

</div>

## Task 2.1 — Initialize the repository

Create a git repository on branch `main` with a `.gitignore` for CMake build
directories and an `.editorconfig`.

- [ ] `.gitignore` ignores `build/`

<details class="solution">
<summary>Solution</summary>

```sh
git init -b main
```

`.gitignore`:

```gitignore
{{#include ../../solutions/c/02-project-init/.gitignore}}
```

`.editorconfig`:

```ini
{{#include ../../solutions/c/02-project-init/.editorconfig}}
```

Always build *out of source* (`cmake -B build`), so generated files never mix
with yours.

</details>

## Task 2.2 — License it

C projects use everything from MIT to GPL. Pick one (the reference solution uses
MIT) and add the full text as `LICENSE`.

## Task 2.3 — Lay out the project

```text
slug/
├── CMakeLists.txt
├── include/slug/slug.h   ← public header: what users #include <slug/slug.h>
├── src/slug.c            ← library implementation
└── cli/main.c            ← the slug program
```

Write a `CMakeLists.txt` that defines a library target `slug` (with an alias
`slug::slug`) and an executable whose output name is `slug`. For now, the
library has one function, `const char *slug_version(void)`, and the program
prints it.

- [ ] `cmake -S . -B build && cmake --build build && ./build/slug` runs
- [ ] the version is written once, in `project(... VERSION ...)`

<details class="hint">
<summary>Hint 1 — modern CMake</summary>

Think in *targets*, not variables: `target_include_directories(slug PUBLIC include)`
means "slug's users get this include path too", and `target_compile_features(slug PUBLIC c_std_11)`
requires C11 for slug *and* its users. Avoid `include_directories()` and global
`CMAKE_C_FLAGS`.

</details>

<details class="hint">
<summary>Hint 2 — the version</summary>

`project(slug VERSION 0.1.0)` sets `PROJECT_VERSION`. Pass it to the compiler:
`target_compile_definitions(slug PRIVATE SLUG_VERSION="${PROJECT_VERSION}")`.

</details>

<details class="hint">
<summary>Hint 3 — two targets named slug?</summary>

Target names must be unique, so call the executable `slug-cli` and set
`OUTPUT_NAME slug`. The files don't clash: `libslug.a` and `slug`.

</details>

<details class="solution">
<summary>Solution</summary>

`CMakeLists.txt`:

```cmake
{{#include ../../solutions/c/02-project-init/CMakeLists.txt}}
```

`include/slug/slug.h`:

```c
{{#include ../../solutions/c/02-project-init/include/slug/slug.h}}
```

`extern "C"` lets C++ code include the header too: C++ is a big share of C
libraries' users.

</details>

## Task 2.4 — README, commit, publish

Write a short `README.md` with build instructions, commit, and push to a new
public GitHub repository.

- [ ] `git remote get-url origin` points to your repository

<details class="solution">
<summary>Solution</summary>

```sh
git add -A
git commit -m "Create CMake project with library and CLI"
gh auth login
gh repo create slug --public --source . --push
```

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify c 2
```

</div>

## Going further

- Read [An Introduction to Modern CMake](https://cliutils.gitlab.io/modern-cmake/).
- Try the same project with [Meson](https://mesonbuild.com): how do the two
  compare in readability?

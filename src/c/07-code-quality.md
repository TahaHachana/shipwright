# Stage 7 — Code quality

<div class="stage-goal">

**Goal:** strict warnings on your own code (and only your own code), CMake presets
for development and sanitizer builds, clang-format and clang-tidy at **pinned**
versions, and a git hook that runs them.

**Why it matters:** in C, the compiler's warnings and the sanitizers *are* the
safety features other languages build in. Using them well is the difference
between finding a buffer overflow in CI and finding it in a CVE.

</div>

## Task 7.1 — Warnings, but not for your users

Add strict warnings to your targets with a `slug_warnings(target)` CMake
function: `-Wall -Wextra -Wpedantic -Wconversion …` for GCC/Clang, `/W4` for
MSVC, applied only when slug is the top-level project.

- [ ] `CMakeLists.txt` never contains `-Werror`
- [ ] the build is warning-free

<details class="hint">
<summary>Hint 1 — why not -Werror in CMakeLists.txt?</summary>

A new compiler release adds warnings. If your CMakeLists forces `-Werror`, every
project that embeds slug breaks the day its users upgrade their compiler. Make
warnings errors in **your** builds (presets and CI) with the
`CMAKE_COMPILE_WARNING_AS_ERROR` variable (CMake 3.24+).

</details>

## Task 7.2 — Presets

Create `CMakePresets.json` with configure, build and test presets: **dev**
(Debug, warnings are errors, `compile_commands.json`), **asan** (dev with
`-fsanitize=address,undefined`), **release**, and a **dev** workflow preset.

- [ ] `cmake --workflow --preset dev` configures, builds and tests
- [ ] the asan tests pass

<details class="solution">
<summary>Solution</summary>

`CMakePresets.json`:

```json
{{#include ../../solutions/c/07-code-quality/CMakePresets.json}}
```

The warnings function in `CMakeLists.txt`:

```cmake
{{#include ../../solutions/c/07-code-quality/CMakeLists.txt:35:52}}
```

(The `configuration` fields matter for multi-config generators such as Visual
Studio. You'll meet them in stage 9.)

</details>

## Task 7.3 — clang-format and clang-tidy, pinned

clang-format's output changes between LLVM releases, so "run clang-format" is
ambiguous. Pin exact versions and run them with `uvx`:

```sh
uvx --from clang-format==23.1.5 clang-format -i src/*.c src/*.h include/slug/*.h cli/*.c tests/*.c
uvx --from clang-tidy==23.1.4 clang-tidy -p build/dev src/slug.c cli/main.c
```

Write a `.clang-format` and a `.clang-tidy`. Start clang-tidy from broad groups
(`bugprone-*`, `cert-*`, `clang-analyzer-*`, `misc-*`, `portability-*`,
`readability-*`), then **fix** what is real and **disable, with a written reason**,
what doesn't fit portable C.

- [ ] both tools report nothing

<details class="hint">
<summary>Hint 1 — what clang-tidy will say</summary>

Roughly 40 findings, of two kinds:

- **Real**: bitwise operations on signed values in the UTF-8 decoder (cast to
  `uint32_t` first), an assignment inside an `if`, `main` being too complex
  (split argument parsing out), and `strcat` in a loop, which is quadratic (use
  `memcpy` and track the end).
- **Not for us**: "use `fprintf_s`" (Annex K doesn't exist in glibc or macOS),
  unchecked `fprintf` to stderr, `malloc` pointer conversions, and an
  implicit-bool rule written for C++.

</details>

<details class="solution">
<summary>Solution</summary>

`.clang-format`:

```yaml
{{#include ../../solutions/c/07-code-quality/.clang-format}}
```

`.clang-tidy`:

```yaml
{{#include ../../solutions/c/07-code-quality/.clang-tidy}}
```

</details>

## Task 7.4 — A pre-commit hook

Store a `pre-commit` hook in `.githooks/` that checks formatting with the pinned
clang-format, then builds and tests with the dev preset, and point git at it.

- [ ] `git config core.hooksPath` prints `.githooks`

<details class="solution">
<summary>Solution</summary>

`.githooks/pre-commit`:

```sh
{{#include ../../solutions/c/07-code-quality/.githooks/pre-commit}}
```

```sh
chmod +x .githooks/pre-commit
git config core.hooksPath .githooks
git add -A && git commit -m "Add presets, sanitizers, clang-format and clang-tidy"
```

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify c 7
```

</div>

## Going further

- Run the tests under [Valgrind](https://valgrind.org) (your distribution packages it):
  `valgrind --leak-check=full ./build/dev/tests/test_slug`.
- `cppcheck --enable=all src cli` is another static analyzer, also packaged by most distributions.

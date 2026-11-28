# Stage 4 — Tests

<div class="stage-goal">

**Goal:** a test program run by CTest, with unit tests for the internals and the
shared spec vectors, without any test or JSON library.

**Why it matters:** C has no standard test framework, and memory bugs hide until
they don't. A test suite that runs with one command, locally, in CI, and under
sanitizers (stage 7), is your main defence.

</div>

## Task 4.1 — Enable CTest

Add testing to the build, but only when slug is the top-level project. A project
that embeds slug (stage 10) must not build and run your tests.

- [ ] `ctest --test-dir build` runs (even with zero tests)

<details class="hint">
<summary>Hint 1</summary>

`include(CTest)` adds a `BUILD_TESTING` option (ON by default) and enables
`ctest`. Guard it with `if(PROJECT_IS_TOP_LEVEL)`, and keep the tests in
`tests/CMakeLists.txt` with `add_subdirectory(tests)`.

</details>

## Task 4.2 — A minimal harness

Write `tests/test_slug.c`: a `CHECK(condition, format, ...)` macro that counts
checks and failures and prints `file:line` for each failure, unit tests for the
defaults, separators, "`*out` untouched on failure", and `slug__truncate`, and a
`main` that returns non-zero if anything failed. Register it with `add_test`.

- [ ] `ctest --test-dir build --output-on-failure` passes

<details class="hint">
<summary>Hint 1 — the macro</summary>

Wrap multi-statement macros in `do { ... } while (0)`, so that they behave like
one statement after an `if`. `fprintf(stderr, __VA_ARGS__)` forwards the
message.

</details>

## Task 4.3 — The spec vectors, without a JSON library

Download the [spec vectors](../spec/slug.md#test-vectors) to
`tests/data/vectors.json` (unchanged!). C can't read JSON without a library, so
**generate C code from it at build time**: a CMake script that writes
`vectors.inc`, an array of structs the test program `#include`s.

- [ ] changing `vectors.json` regenerates `vectors.inc` on the next build
- [ ] every non-Unicode vector passes

<details class="hint">
<summary>Hint 1 — CMake reads JSON</summary>

Since 3.19, `string(JSON <out> GET <json> cases 0 name)` reads JSON, and
`string(JSON <out> LENGTH <json> cases)` counts. A script run with
`cmake -P gen_vectors.cmake` can loop over the cases and `file(WRITE)` C
initializers. Hook it into the build with `add_custom_command(OUTPUT vectors.inc ...
DEPENDS vectors.json)`.

</details>

<details class="hint">
<summary>Hint 2 — details that bite</summary>

- Escape `\`, `"`, newlines and tabs when writing C string literals.
- `string(JSON)` returns JSON booleans as `ON`/`OFF`, and sets its
  `ERROR_VARIABLE` to `NOTFOUND` when there was *no* error.
- MSVC reads source files in the local code page unless told `/utf-8`.

</details>

<details class="solution">
<summary>Solution</summary>

`tests/CMakeLists.txt`:

```cmake
{{#include ../../solutions/c/04-unit-tests/tests/CMakeLists.txt}}
```

`tests/gen_vectors.cmake`:

```cmake
{{#include ../../solutions/c/04-unit-tests/tests/gen_vectors.cmake}}
```

`tests/test_slug.c`:

```c
{{#include ../../solutions/c/04-unit-tests/tests/test_slug.c}}
```

```sh
cmake -S . -B build && cmake --build build && ctest --test-dir build --output-on-failure
git add -A && git commit -m "Add tests and spec vectors"
```

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify c 4
```

</div>

## Going further

- Try a framework: [Unity](https://www.throwtheswitch.org/unity),
  [cmocka](https://cmocka.org) or [Criterion](https://github.com/Snaipe/Criterion).
  What do they add over 20 lines of macro?
- Fuzz `slug_slugify` with [libFuzzer](https://llvm.org/docs/LibFuzzer.html)
  (`-fsanitize=fuzzer,address`).

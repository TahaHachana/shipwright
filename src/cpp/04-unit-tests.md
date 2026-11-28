# Stage 4 — Tests

<div class="stage-goal">

**Goal:** a Catch2 test suite (unit tests, the internal helper, and the shared spec
vectors), each test case registered with CTest.

**Why it matters:** C++ has a mature testing ecosystem. A framework gives
readable failure messages, parametrized tests and test discovery, and costs you
a dependency to manage, which is stage 5's subject.

</div>

## Task 4.1 — Add Catch2

Enable CTest when slug is the top-level project (as in
[the C track](../c/04-unit-tests.md#task-41--enable-ctest)), and get Catch2 v3 with
`FetchContent`, pinned by URL and SHA-256. Stage 5 moves it to vcpkg.

- [ ] `Catch2::Catch2WithMain` links into a `slug_tests` executable

## Task 4.2 — Unit tests

In `tests/test_slug.cpp`: defaults, accepted and rejected separators (with
`GENERATE`), the exception's character and message, that a failed setter leaves
the options unchanged, and `slug::detail::truncate` with a table of cases.

- [ ] `ctest --test-dir build --output-on-failure` passes

<details class="hint">
<summary>Hint 1 — Catch2 in brief</summary>

`TEST_CASE("name") { CHECK(a == b); }`. `CHECK` continues after a failure,
`REQUIRE` stops. `CHECK_THROWS_AS(expr, Type)` checks exceptions.
`GENERATE(1, 2, 3)` runs the test once per value, and `CAPTURE(x)` prints `x`
when something fails.

</details>

## Task 4.3 — The spec vectors

Download the vectors to `tests/data/vectors.json`. As in C, generate C++ code
from them at build time with a CMake script, here a `std::vector<Vector>` with
`std::optional` maximum lengths, and give each case its own section
(`DYNAMIC_SECTION(name)`). Register everything with `catch_discover_tests`.

- [ ] `ctest -N` lists each Catch2 test case separately

<details class="solution">
<summary>Solution</summary>

`tests/CMakeLists.txt`:

```cmake
{{#include ../../solutions/cpp/04-unit-tests/tests/CMakeLists.txt}}
```

`tests/test_slug.cpp`:

```cpp
{{#include ../../solutions/cpp/04-unit-tests/tests/test_slug.cpp}}
```

`tests/test_vectors.cpp`:

```cpp
{{#include ../../solutions/cpp/04-unit-tests/tests/test_vectors.cpp}}
```

The generator script, `tests/gen_vectors.cmake`, is
[the C track's](../c/04-unit-tests.md#task-43--the-spec-vectors-without-a-json-library)
with C++ initializers (`std::nullopt`, `std::size_t{9}`).

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify cpp 4
```

</div>

## Going further

- Catch2 has [benchmarks](https://github.com/catchorg/Catch2/blob/devel/docs/benchmarks.md):
  measure `slugify` on a long text.
- Compare with [GoogleTest](https://google.github.io/googletest/), the other big
  C++ test framework.

# Stage 6 — The CLI & integration tests

<div class="stage-goal">

**Goal:** a `slug` program built with CLI11 from vcpkg, mapped onto the
[spec's exit codes](../spec/slug.md#command-line-interface), tested end to end
through CTest.

**Why it matters:** unlike C, C++ has good argument-parsing libraries. Using one
well means knowing where its conventions differ from your spec.

</div>

## Task 6.1 — CLI11

Add `cli11` to `vcpkg.json`, then write `cli/main.cpp` with
[CLI11](https://cliutils.github.io/CLI11/book/): positional text, `-s/--sep`
(validated through the library), `-m/--max`, `-k/--keep-case`, `-V/--version`.

- [ ] options work before and after the text, and `--` ends options

<details class="hint">
<summary>Hint 1 — exit codes</summary>

`CLI11_PARSE(app, argc, argv)` exits with CLI11's own codes (105, 109…), not the
spec's 2. Call `app.parse` yourself: catch `CLI::Success` (`--help`/`--version`)
and return `app.exit(e)`, which is 0. Catch `CLI::ParseError`, let `app.exit(e)` print
the message, and return 2.

</details>

<details class="hint">
<summary>Hint 2 — validating --sep</summary>

`->check(fn)` takes a function returning an empty string on success, or the
error message. Call `slug::Options{}.separator(c)` inside it and return the
exception's `what()`.

</details>

<details class="hint">
<summary>Hint 3 — streams and pipes</summary>

`std::ios::sync_with_stdio(false)` makes iostreams fast. Ignore `SIGPIPE` and
treat a failed `std::cout` with `errno == EPIPE` as a normal end, as in
[the C track](../c/06-cli.md).

</details>

<details class="solution">
<summary>Solution</summary>

`cli/main.cpp`:

```cpp
{{#include ../../solutions/cpp/06-cli/cli/main.cpp}}
```

</details>

## Task 6.2 — Test the real program

Reuse [the C track's](../c/06-cli.md#task-62--test-the-real-program-with-ctest)
`run_cli.cmake` and `cli_test()`: the CLI behaves the same, so the same tests
apply.

- [ ] `ctest --test-dir build` runs the CLI tests, and they pass

<details class="solution">
<summary>Solution</summary>

Added to `tests/CMakeLists.txt`:

```cmake
{{#include ../../solutions/cpp/06-cli/tests/CMakeLists.txt:29:}}
```

</details>

## Check your work

<div class="checkpoint">

```sh
git add -A && git commit -m "Add slug command-line tool"
shipwright-verify cpp 6
```

</div>

# Stage 6 — The CLI & integration tests

<div class="stage-goal">

**Goal:** a portable `slug` program that follows the [spec's CLI](../spec/slug.md#command-line-interface)
on Linux, macOS and Windows, including exit codes and closed pipes, tested end to
end through CTest.

**Why it matters:** in C, the "standard" tools for a CLI aren't standard:
`getopt_long` and `getline` are POSIX, not C, and don't exist with MSVC. A CLI
that only builds on Linux has excluded a third of its users.

</div>

## Task 6.1 — Parse arguments by hand

Write `cli/main.c` with its own argument parser:

- `-s CHAR`/`--sep CHAR`/`--sep=CHAR`, `-m N`/`--max N`/`--max=N`,
  `-k`/`--keep-case`, `-h`/`--help`, `-V`/`--version`,
- options may come before or after the text, and `--` ends options,
- text arguments are joined with spaces; without any, read lines from stdin,
- usage errors → message on stderr, exit **2**; I/O error or out of memory → **1**.

- [ ] `./build/slug "one two" --sep _` prints `one_two`
- [ ] `./build/slug --sep x foo; echo $?` prints an error and `2`

<details class="hint">
<summary>Hint 1 — structure</summary>

Fill a `struct cli` (an action, the options, the text words) in a
`parse_args()` function, then act on it in `main`. Validate the separator with
the library's `slug_options_validate()`, and parse numbers yourself, rejecting
signs, junk and overflow: `strtoul` accepts `-1` and wraps it around.

</details>

<details class="hint">
<summary>Hint 2 — lines of any length</summary>

`getline()` is POSIX. With plain C, read with `fgets()` into a buffer, and when
the chunk doesn't end in `'\n'` (and you're not at end of file), double the
buffer with `realloc()` and keep reading. Strip `'\n'` and `'\r'`.

</details>

<details class="hint">
<summary>Hint 3 — closed pipes</summary>

`seq 1 100000 | slug | head -1`: when `head` exits, the next write raises
**SIGPIPE**, which kills your process (exit 141) by default. Ignore it with
`signal(SIGPIPE, SIG_IGN)` (inside `#ifdef SIGPIPE`, since Windows has none), then a
failed write sets `errno` to `EPIPE`. Check `fflush(stdout)` and `ferror(stdout)`
at the end, and treat `EPIPE` as a normal end.

</details>

<details class="solution">
<summary>Solution</summary>

`cli/main.c`:

```c
{{#include ../../solutions/c/06-cli/cli/main.c}}
```

</details>

## Task 6.2 — Test the real program with CTest

CTest can only check "exit code zero or not", and shell scripts don't run on
Windows. Write `tests/run_cli.cmake`, a CMake script that runs the program with
`execute_process`, feeds it stdin from a file, and compares the exit code,
stdout and stderr. Add a `cli_test()` CMake function that registers one test per
case.

- [ ] `ctest --test-dir build` runs a dozen or more CLI tests, and they pass
- [ ] a deliberately wrong expectation makes a test fail

<details class="hint">
<summary>Hint 1 — passing data through add_test</summary>

`add_test` treats `;` as a list separator, so encode argument lists with another
character (`|`) and newlines as a literal `\n`, and decode them in the script.
Normalize `\r\n` to `\n` in the output (Windows text mode).

</details>

<details class="solution">
<summary>Solution</summary>

Added to `tests/CMakeLists.txt`:

```cmake
{{#include ../../solutions/c/06-cli/tests/CMakeLists.txt:24:}}
```

`tests/run_cli.cmake`:

```cmake
{{#include ../../solutions/c/06-cli/tests/run_cli.cmake}}
```

```sh
cmake --build build && ctest --test-dir build --output-on-failure
git add -A && git commit -m "Add slug command-line tool"
```

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify c 6
```

</div>

## Going further

- Run the CLI tests under the sanitizers (stage 7) with a very long stdin line,
  to exercise the buffer growth.
- Compare with a library parser such as [argtable3](https://github.com/argtable/argtable3)
  or [cargs](https://likle.github.io/cargs/).

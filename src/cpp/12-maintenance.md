# Stage 12 — Maintenance

<div class="stage-goal">

**Goal:** Dependabot moving your vcpkg baseline, a documented process for the
overlay port, templates, and one full maintenance cycle up to 0.2.0.

**Why it matters:** see [the C track's stage 12](../c/12-maintenance.md). vcpkg
makes C++ dependencies automatable, *except* the ones you package yourself.

</div>

## Task 12.1 — Dependabot for vcpkg

Dependabot's `vcpkg` ecosystem updates `builtin-baseline`, and with it every
registry package. Overlay ports aren't covered: document their update in
`CONTRIBUTING.md`.

<details class="solution">
<summary>Solution</summary>

```yaml
{{#include ../../solutions/cpp/12-maintenance/.github/dependabot.yml}}
```

</details>

## Task 12.2 — Templates

Same as in [the C track](../c/12-maintenance.md#task-122--templates).

## Task 12.3 — The maintenance loop

The same feature as in every track: `SLUG_SEP` and `SLUG_MAX` set defaults,
options win, and invalid values are usage errors. Release it as 0.2.0, bumping
the version in `CMakeLists.txt`, both `vcpkg.json` files, and the man page.

- [ ] `SLUG_SEP=_ slug "a b"` prints `a_b`, and `--sep` still wins
- [ ] `SLUG_SEP=x slug a` is an error (exit code 2), not a quiet fallback
- [ ] the tests pass with `SLUG_SEP=x` exported in your shell

<details class="hint">
<summary>Hint 1 — CLI11 does most of it</summary>

`->envname("SLUG_SEP")` on the option reads the variable, gives the command line
precedence, and shows `(Env:SLUG_SEP)` in `--help`.

</details>

<details class="hint">
<summary>Hint 2 — …but test the invalid case</summary>

Write the `SLUG_SEP=x` test before believing it works. CLI11 reports an
environment value it can't *convert* (`SLUG_MAX=ten`), but **silently ignores**
one that fails a *validator*: `SLUG_SEP=x` quietly falls back to `-`. In a script
that's a silent data change. Validate `SLUG_SEP` yourself before parsing.

</details>

<details class="solution">
<summary>Solution</summary>

The option definitions and the explicit check in `cli/main.cpp`:

```cpp
{{#include ../../solutions/cpp/12-maintenance/cli/main.cpp:69:87}}
```

New tests in `tests/CMakeLists.txt` (with `run_cli.cmake` from
[the C track's stage 12](../c/12-maintenance.md), which unsets the variables):

```cmake
{{#include ../../solutions/cpp/12-maintenance/tests/CMakeLists.txt:77:}}
```

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify cpp 12
```

</div>

## You shipped it 🎉

You took a C++ library from an empty directory to a maintained release: a pinned
toolchain, a value-based API with exceptions, dependencies from vcpkg including
a port you wrote, CLI11, warnings, sanitizers and pinned linters, a compiler matrix,
a CMake package that brings its dependencies along, a vcpkg port of your own
library, and source and CLI releases.

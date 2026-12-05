# Stage 12 — Maintenance

<div class="stage-goal">

**Goal:** automated updates where they're possible (GitHub Actions), a documented
manual process where they aren't (fetched C sources), issue and pull request
templates, and one full maintenance cycle up to the 0.2.0 release.

**Why it matters:** releasing 0.1.0 is the beginning. In C, much of the
maintenance automation other ecosystems take for granted doesn't exist, so you
write down the process instead. See
[Open source hygiene](../common/open-source-hygiene.md#maintainer-habits).

</div>

## Task 12.1 — Dependabot, and what it can't do

Add `.github/dependabot.yml` for GitHub Actions. Dependabot has **no ecosystem for
FetchContent URLs**, so document in `CONTRIBUTING.md` how to update anyascii:
new URL and new SHA-256, in the same commit.

- [ ] both are committed

<details class="solution">
<summary>Solution</summary>

```yaml
{{#include ../../solutions/c/12-maintenance/.github/dependabot.yml}}
```

</details>

## Task 12.2 — Templates

Add issue forms, an issue template `config.yml` that sends security reports to
private reporting, and a pull request template that asks for the sanitizer build.

- [ ] "New issue" on GitHub offers your forms

## Task 12.3 — The maintenance loop

A user writes: *"I always pass `--sep _` in my scripts. Could I set it once?"*
Go through the full loop:

1. **Issue**: label it, decide: `SLUG_SEP` and `SLUG_MAX` environment
   variables as defaults, options win, invalid values are usage errors naming the
   variable.
2. **Branch**, **change** (CLI, `--help`, the man page's ENVIRONMENT section,
   tests), **pull request** with `Closes #<n>`, green CI, merge.
3. **Release 0.2.0**: bump `project(VERSION)` and the man page, date the
   changelog, tag, push.

- [ ] `SLUG_SEP=_ slug "a b"` prints `a_b`, and `--sep` still wins
- [ ] the tests pass even with `SLUG_SEP=x` exported in your shell

<details class="hint">
<summary>Hint 1 — hermetic CLI tests</summary>

In `run_cli.cmake`, run the program through
`cmake -E env --unset=SLUG_SEP --unset=SLUG_MAX <the test's variables> slug ...`,
so no test can see the developer's environment.

</details>

<details class="hint">
<summary>Hint 2 — ABI version</summary>

The library's API doesn't change, but 0.1 → 0.2 changes the SOVERSION
(`libslug.so.0.2`): programs linked against 0.1 must be relinked. That's the
price of lockstep versioning in 0.x. Say so in the changelog.

</details>

<details class="solution">
<summary>Solution</summary>

The new part of `cli/main.c`:

```c
{{#include ../../solutions/c/12-maintenance/cli/main.c:88:102}}
```

New tests in `tests/CMakeLists.txt`:

```cmake
{{#include ../../solutions/c/12-maintenance/tests/CMakeLists.txt:70:}}
```

`CHANGELOG.md`:

````markdown
{{#include ../../solutions/c/12-maintenance/CHANGELOG.md}}
````

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify c 12
```

</div>

## You shipped it 🎉

You took a C library from an empty directory to a maintained release: declared
minimum toolchain versions, a careful API with explicit ownership, generated test
vectors, a portable CLI, warnings, sanitizers and pinned linters, a compiler
matrix in CI, a proper install with a CMake package, pkg-config and a versioned
shared library, and source and binary releases.

That's what the tools in the other tracks do for you. Now you know what's
under them.

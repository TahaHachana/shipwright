# Stage 8 — Documentation & community files

<div class="stage-goal">

**Goal:** a documented public header, a manual page for the CLI, a README
covering building and using the library, a changelog ready for the first release,
and the files that tell people how to contribute and report security issues.

**Why it matters:** for a C library, the header *is* the reference
documentation, and on Unix-like systems `man slug` is where users look first.
Community files decide whether people contribute. See
[Open source hygiene](../common/open-source-hygiene.md).

</div>

## Task 8.1 — Document the header

Every public declaration in `include/slug/slug.h` should say what it does, its
parameters, its return value, who owns returned memory, and what happens on
failure. Use Doxygen syntax (`@param`, `@return`), which IDEs, clangd and Doxygen
all understand.

- [ ] a user can write correct code from the header alone

## Task 8.2 — Rewrite the README

Turn the stage 2 README into a real front page: name and pitch, **Build and
install** (compiler and CMake requirements, the downloaded dependency), **Use the
CLI**, **Use the library** with a complete C example that frees what it gets,
**Supported platforms**, **Contributing**, **License** (both licenses).

- [ ] the C example compiles with `-Wall -Wextra -Werror`

<details class="solution">
<summary>Solution</summary>

````markdown
{{#include ../../solutions/c/08-docs/README.md}}
````

</details>

## Task 8.3 — A manual page

Write `docs/slug.1` in the `man` macro language: NAME, SYNOPSIS, DESCRIPTION,
OPTIONS, EXIT STATUS, EXAMPLES. Stage 10 installs it, so `man slug` works.

- [ ] `man ./docs/slug.1` displays it
- [ ] `groff -man -Tutf8 -ww -z docs/slug.1` prints no warnings

<details class="hint">
<summary>Hint 1</summary>

`.TH` starts the page, `.SH` starts a section, `.TP` an indented paragraph with a
label, `.B` and `.I` are bold and italic, and a literal `-` is written `\-`. Look at
any short man page in `/usr/share/man/man1` for a model
(`zcat /usr/share/man/man1/head.1.gz`).

</details>

<details class="solution">
<summary>Solution</summary>

`docs/slug.1`:

```text
{{#include ../../solutions/c/08-docs/docs/slug.1}}
```

</details>

## Task 8.4 — Changelog and community files

Create `CHANGELOG.md` ([Keep a Changelog](https://keepachangelog.com)),
`CONTRIBUTING.md` (presets, pinned tools, the sanitizer build, memory rules),
`CODE_OF_CONDUCT.md`, and `SECURITY.md`. Memory-safety bugs in a C library are
security bugs: enable **Private vulnerability reporting**.

- [ ] GitHub's *Insights → Community Standards* page is (almost) all green

<details class="solution">
<summary>Solution</summary>

`CONTRIBUTING.md`:

````markdown
{{#include ../../solutions/c/08-docs/CONTRIBUTING.md}}
````

`CHANGELOG.md`, `CODE_OF_CONDUCT.md` and `SECURITY.md` follow the
[Rust track](../rust/08-docs.md#task-84--contributing-conduct-security).

```sh
git add -A && git commit -m "Add documentation, man page and changelog"
git push
```

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify c 8
```

</div>

## Going further

- Generate HTML reference docs with [Doxygen](https://www.doxygen.nl)
  (`doxygen -g`, then point `INPUT` at `include/`).
- Write the man page in Markdown and convert it with
  [pandoc](https://pandoc.org) or [scdoc](https://git.sr.ht/~sircmpwn/scdoc).

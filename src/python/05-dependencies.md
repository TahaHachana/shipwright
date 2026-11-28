# Stage 5 — Using libraries

<div class="stage-goal">

**Goal:** transliterate Unicode with a third-party package chosen with its
**license** in mind, understand version specifiers and the lockfile, pass the
**full** spec, and know how to depend on code from an index, from git, or from a
local checkout.

**Why it matters:** every dependency is code your users install, under its
license. In Python the most popular package for a job isn't always one you can
use.

</div>

## Task 5.1 — Choose a package, read the license

Search [PyPI](https://pypi.org) for transliteration libraries and compare the
candidates on license, maintenance, dependencies and output. Read the
*License* classifier and the license file of each one.

- [ ] you can explain your choice in one sentence (put it in the commit message!)

<details class="hint">
<summary>Hint 1 — the trap</summary>

The best-known package, [`Unidecode`](https://pypi.org/project/Unidecode/), is
licensed **GPL-2.0-or-later**. Your package is MIT. Importing a GPL library makes
the combined program GPL when distributed, so every user of *your* package would
inherit GPL obligations they never agreed to. That's a real problem for an MIT
library. ([Choosing a license](../common/licensing.md#your-dependencies-licenses).)

</details>

<details class="hint">
<summary>Hint 2 — the candidates</summary>

| Package | License | Latest | Dependencies |
|---------|---------|--------|--------------|
| [`anyascii`](https://pypi.org/project/anyascii/) | ISC (permissive) | 0.3.3, 2025 | none |
| [`Unidecode`](https://pypi.org/project/Unidecode/) | GPL-2.0-or-later | 1.4.0, 2025 | none |
| [`text-unidecode`](https://pypi.org/project/text-unidecode/) | Artistic / GPL | 1.3, 2019 | none |

All pass our vectors. The reference solution uses `anyascii`, which ships type
hints too (a `py.typed` file).

</details>

## Task 5.2 — Add it and read what changed

Add the package as a runtime dependency, then look at `pyproject.toml`,
`uv.lock` and `uv tree`.

- [ ] `[project] dependencies` lists the package with a `>=` specifier
- [ ] you can explain what the specifier means and what `uv.lock` adds

<details class="hint">
<summary>Hint 1 — specifiers vs. the lockfile</summary>

`anyascii>=0.3.3` in `pyproject.toml` is what your package *needs*. It's published
with your package, so keep it loose: an upper bound like `<0.4` would block
your users from upgrading even when nothing breaks.
`uv.lock` is what *your* environments *use*: exact versions and hashes, never
published. Libraries publish the range, and developers and CI use the lock.

</details>

<details class="solution">
<summary>Solution</summary>

```sh
uv add anyascii
uv tree
```

```toml
dependencies = [
    "anyascii>=0.3.3",
]
```

</details>

## Task 5.3 — Use it

Transliterate the input before finding words (spec step 1). Update the unit test
that documented the old behaviour, and remove the `skip` from the vector test.

- [ ] `uv run pytest` passes **all** vectors, Unicode ones included

<details class="solution">
<summary>Solution</summary>

In `src/slug/_core.py`:

```python
{{#include ../../solutions/python/05-dependencies/src/slug/_core.py:9}}

# ...

{{#include ../../solutions/python/05-dependencies/src/slug/_core.py:74}}
```

Add a `>>> slugify("Crème Brûlée")` example to the docstring too: doctests run it.

```sh
uv run pytest
git add -A
git commit -m "Transliterate non-ASCII text with anyascii" \
  -m "anyascii is ISC-licensed; Unidecode is GPL, incompatible with our MIT license."
```

</details>

## Task 5.4 — Dependencies from source

Try each of these **temporarily**, on a throwaway branch, running the tests after
each:

1. **From git**, pinned to a tag. Check the tags first
   (`git ls-remote --tags https://github.com/anyascii/anyascii`). This repository
   holds anyascii for a dozen languages, and the Python package lives in
   `impl/python`, so you need a `subdirectory`:
   `uv add "anyascii @ git+https://github.com/anyascii/anyascii@0.3.3#subdirectory=impl/python"`.
   Look at what uv wrote to `[tool.uv.sources]`.
2. **From a local checkout**: clone it next to your project and
   `uv add --editable ../anyascii/impl/python`. Put a `print` in its code and run
   your tests.

- [ ] you know where each source is recorded and which ones a published package can use

<details class="solution">
<summary>Solution: when to use what</summary>

| Source | Recorded in | Works for your users? |
|--------|-------------|-----------------------|
| index (PyPI) | `dependencies` (+ `uv.lock`) | ✅ |
| git | `[tool.uv.sources]` (+ `uv.lock`) | ❌ PyPI rejects direct git dependencies in `dependencies` |
| local path | `[tool.uv.sources]` | ❌ only on your machine |

`[tool.uv.sources]` is a uv feature for development: the published metadata
still says just `anyascii>=0.3.3`. Clean up: `git switch main && git branch -D <branch>`.

</details>

## Task 5.5 — Audit

```sh
uv run --with pip-audit pip-audit --skip-editable   # known vulnerabilities
uv run --with pip-licenses pip-licenses             # the license of every installed package
```

`--with` adds a tool to the environment for this one command, without adding it
to your project. (Not `uvx pip-audit`: that would audit uvx's own throwaway
environment instead of your project's.)

- [ ] no known vulnerabilities, and no license you can't accept

## Check your work

<div class="checkpoint">

```sh
shipwright-verify python 5
```

</div>

## Going further

- `uv lock --upgrade-package anyascii` updates one dependency in the lockfile.
- `uv tree --outdated` shows what could be upgraded.
- Read [Specifying dependencies](https://packaging.python.org/en/latest/specifications/dependency-specifiers/)
  and uv's [dependency sources](https://docs.astral.sh/uv/concepts/projects/dependencies/#dependency-sources).

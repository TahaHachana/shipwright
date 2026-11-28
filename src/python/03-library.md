# Stage 3 — The library

<div class="stage-goal">

**Goal:** a typed, documented package implementing the [`slug` spec](../spec/slug.md)
for ASCII text, with a Pythonic API that's hard to misuse.

**Why it matters:** once people import your package, every public name and
parameter is a promise ([SemVer](../common/semver-and-changelogs.md)). Python
has no compiler to stop a user from relying on internals, so you have to mark
clearly what's public.

</div>

Transliteration comes in stage 5. For now, treat every non-ASCII character like
punctuation, as the spec says.

## Task 3.1 — Design the API

The spec's "slugify with options" maps naturally to **keyword-only arguments** in
Python. The checker and your future users rely on:

```python
def slugify(
    text: str,
    *,
    separator: str = "-",
    max_len: int | None = None,
    keep_case: bool = False,
) -> str: ...

class InvalidSeparatorError(ValueError):
    separator: str  # the rejected value
```

- [ ] `slugify("a b", "_")` is a `TypeError`: options can only be passed by name
- [ ] an invalid separator raises `InvalidSeparatorError`, and a negative `max_len` raises `ValueError`

<details class="hint">
<summary>Hint 1 — why keyword-only?</summary>

The bare `*` makes every parameter after it keyword-only. Call sites stay
readable (`slugify(t, max_len=20)` rather than `slugify(t, "-", 20)`), and you can
add, reorder or deprecate options later without breaking anyone.

</details>

<details class="hint">
<summary>Hint 2 — why subclass ValueError?</summary>

An invalid separator *is* a bad value, so `except ValueError` should catch it.
Your own subclass lets callers be more specific, and carries the bad value in an
attribute instead of only in a message they'd have to parse.

</details>

## Task 3.2 — Public and private

Put the implementation in `src/slug/_core.py` (the leading underscore means
"private, don't import me") and re-export the public names from
`src/slug/__init__.py`, listing them in `__all__`.

- [ ] `from slug import slugify, InvalidSeparatorError` works
- [ ] `slug.__all__` lists exactly the public API

<details class="hint">
<summary>Hint 1</summary>

This layout lets you split or rename private modules later without breaking
anyone, as long as `slug` keeps exporting the same names. `__all__` documents
the public surface for readers, tools, and `from slug import *`.

</details>

## Task 3.3 — Implement the algorithm

Implement `slugify` following the spec (steps 2–5), with a private `_truncate`
helper.

- [ ] `slugify("  --Hello, World!--  ")` is `"hello-world"`
- [ ] `max_len` cuts at word boundaries and never leaves a trailing separator

<details class="hint">
<summary>Hint 1 — let a regex find the words</summary>

The spec defines a word as a run of ASCII letters and digits. `re.findall(r"[A-Za-z0-9]+", text)`
returns exactly the words, and `separator.join(words)` handles runs and both ends
at once. Spell out the ranges: `\w` would also match `_` and non-ASCII letters.

</details>

<details class="hint">
<summary>Hint 2 — truncation</summary>

After the join, the slug is pure ASCII. Three cases: it already fits; the
character right after the cut is the separator; otherwise go back to the last
separator in the cut part (`str.rfind`), if there is one.

</details>

## Task 3.4 — Types and docstrings

Annotate every function. Write a module docstring and a docstring for every
public name, with `Args:`, `Returns:` and `Raises:` sections and a `>>>`
example. Keep the empty `py.typed` file that `uv init` created: it tells type
checkers that your package ships type hints
([PEP 561](https://peps.python.org/pep-0561/)).

- [ ] `uv run python -m pydoc slug.slugify` reads well

<details class="solution">
<summary>Solution for tasks 3.1–3.4</summary>

`src/slug/_core.py`:

```python
{{#include ../../solutions/python/03-library/src/slug/_core.py}}
```

`src/slug/__init__.py`:

```python
{{#include ../../solutions/python/03-library/src/slug/__init__.py}}
```

The error message is built in a variable before `raise`. That's a style that ruff
enforces in stage 7: tracebacks then don't print the message twice.

```sh
git add -A && git commit -m "Implement slugify for ASCII text"
```

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify python 3
```

The checker runs every ASCII case from the [spec vectors](../spec/slug.md#test-vectors)
through *your* `slugify`, inside your project's environment.

</div>

## Going further

- Would `Options` as a frozen `dataclass` be better? When does an options object
  beat keyword arguments? (Hint: when callers reuse the same options many times.)
- `typing.Literal` could restrict `separator` to known characters at type-check
  time. What would that cost?

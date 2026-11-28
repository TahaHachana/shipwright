# Stage 4 — Tests

<div class="stage-goal">

**Goal:** a pytest suite with unit tests (including private helpers),
parametrized tests that run the shared spec vectors against the public API, and
doctests that keep docstring examples honest.

**Why it matters:** in a dynamic language, tests are your main safety net:
there's no compiler to catch a renamed argument. They're also how you accept a
stranger's pull request with confidence.

</div>

## Task 4.1 — Add pytest as a development dependency

Your *users* don't need pytest, only contributors do. Add it to a **dependency
group**, not to `[project] dependencies`.

- [ ] `pyproject.toml` has a `[dependency-groups]` table with `dev` containing pytest

<details class="hint">
<summary>Hint 1</summary>

`uv add --dev pytest`. Dependency groups ([PEP 735](https://peps.python.org/pep-0735/))
are a standard place for development-only requirements. They are not part of the
published package metadata. `uv sync` installs the `dev` group by default.

</details>

## Task 4.2 — Unit tests

In `tests/test_core.py`, test the default separator, accepted and rejected
separators (checking the exception *and* its `separator` attribute), the negative
`max_len` error, and the private `_truncate` with a **parametrized** test.

- [ ] `uv run pytest` runs them and they pass

<details class="hint">
<summary>Hint 1 — parametrize</summary>

```python
@pytest.mark.parametrize(("slug", "max_len", "expected"), [
    ("hello-world", 5, "hello"),
    ...
])
def test_truncate(slug: str, max_len: int, expected: str) -> None:
    assert _truncate(slug, max_len, "-") == expected
```

Each row becomes its own test, reported separately. Plain `assert` is enough:
pytest rewrites it to show both values when it fails.

</details>

<details class="hint">
<summary>Hint 2 — exceptions</summary>

`with pytest.raises(InvalidSeparatorError) as excinfo:` checks the type, and
`excinfo.value` is the exception. `match=` checks the message with a regex.

</details>

<details class="solution">
<summary>Solution</summary>

`tests/test_core.py`:

```python
{{#include ../../solutions/python/04-unit-tests/tests/test_core.py}}
```

`test_non_ascii_letters_act_as_separators` documents *current* behaviour. It
will fail in stage 5, and you'll update it.

</details>

## Task 4.3 — The spec vectors

Download the [spec vectors](../spec/slug.md#test-vectors) to
`tests/data/vectors.json` (unchanged!) and write `tests/test_vectors.py` that
generates **one test per case**, named after the case, skipping
`"unicode": true` cases for now.

- [ ] `uv run pytest -v tests/test_vectors.py` shows one named test per case

<details class="hint">
<summary>Hint 1</summary>

```sh
mkdir -p tests/data
curl -fsSL -o tests/data/vectors.json \
  https://raw.githubusercontent.com/TahaHachana/shipwright/main/src/spec/vectors.json
```

Load it with `json` and `Path(__file__).parent`, not a path relative to the
current directory. Then `@pytest.mark.parametrize("case", cases, ids=...)`.

</details>

<details class="hint">
<summary>Hint 2 — the options map straight onto keyword arguments</summary>

The vector options are named `separator`, `max_len` and `keep_case`, exactly like
your parameters, so `slugify(case["input"], **case.get("options", {}))` works.

</details>

<details class="solution">
<summary>Solution</summary>

`tests/test_vectors.py`:

```python
{{#include ../../solutions/python/04-unit-tests/tests/test_vectors.py}}
```

</details>

## Task 4.4 — Doctests

The `>>>` examples in your docstrings are executable. Configure pytest, in
`pyproject.toml`, to collect tests from both `tests/` and `src/`, and to run
docstring examples.

- [ ] `uv run pytest --collect-only -q` lists items from `src/slug/`

<details class="solution">
<summary>Solution</summary>

```toml
[tool.pytest]
testpaths = ["src", "tests"]
# Also run the >>> examples in docstrings as tests.
addopts = ["--doctest-modules"]
```

pytest 9 reads its configuration from a native `[tool.pytest]` table (older
versions used `[tool.pytest.ini_options]`).

```sh
uv run pytest
git add -A && git commit -m "Add unit tests, spec vectors and doctests"
```

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify python 4
```

</div>

## Going further

- Coverage: `uv add --dev pytest-cov`, then `uv run pytest --cov=slug --cov-report=term-missing`.
- Property-based testing with [Hypothesis](https://hypothesis.readthedocs.io):
  assert that the output only contains `[a-z0-9-]`, never starts or ends with `-`,
  and that `slugify(slugify(x)) == slugify(x)`, for generated inputs.

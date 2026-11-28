# Stage 7 — Code quality

<div class="stage-goal">

**Goal:** formatting, linting and strict type checking configured in
`pyproject.toml` and pinned as development dependencies, your oldest supported
Python *proven* to work, and a git hook that runs the checks before each commit.

**Why it matters:** in Python, many bugs only appear at runtime. A linter and a
type checker catch a good share of them before anyone runs the code. Committed
configuration means every contributor, and CI, gets the same results.

</div>

## Task 7.1 — ruff

[ruff](https://docs.astral.sh/ruff/) replaces black, isort, flake8 and dozens
of plugins with one fast tool. Add it as a development dependency, configure it in
`pyproject.toml` with a deliberate rule selection, then format and fix.

- [ ] `uv run ruff format --check .` and `uv run ruff check .` pass

<details class="hint">
<summary>Hint 1 — choosing rules</summary>

ruff's defaults (`E4`, `E7`, `E9`, `F`) are minimal. Popular additions: `I`
(import order), `UP` (modern syntax for your `requires-python`), `B` (likely
bugs), `SIM`, `RUF`, and `D` (docstrings) with a `convention` matching your
style. Add a few at a time.

</details>

<details class="hint">
<summary>Hint 2 — what it will find</summary>

With `D` enabled, ruff checks docstrings against a convention. Without
`[tool.ruff.lint.pydocstyle] convention = "google"`, it picks rules that disagree
with Google-style `Args:`/`Raises:` sections (for example, wanting a blank line
after the last section). Declare the convention instead of ignoring rule codes
one by one.

</details>

<details class="solution">
<summary>Solution</summary>

```sh
uv add --dev ruff mypy
uv run ruff format .
uv run ruff check --fix .
```

The tool configuration in `pyproject.toml`:

```toml
{{#include ../../solutions/python/07-code-quality/pyproject.toml:36:}}
```

Pinning ruff in the dev group (and so in `uv.lock`) matters: a new ruff release
can add rules or change formatting, and you want that as a reviewed update, not a
surprise in CI.

</details>

## Task 7.2 — mypy, strictly

Enable mypy's `strict` mode and type-check both `src` and `tests`.

- [ ] `uv run mypy src tests` reports no issues

<details class="hint">
<summary>Hint 1</summary>

`strict = true` under `[tool.mypy]` turns on every optional check, including
"every function must be annotated". Since we annotated everything from the
start, it should pass. Type the tests too: pytest fixtures have types like
`pytest.CaptureFixture[str]`.

</details>

## Task 7.3 — Prove your oldest Python

`requires-python = ">=3.11"` is a promise. Run the tests on 3.11.

- [ ] `uv run --isolated --python 3.11 pytest` passes

<details class="hint">
<summary>Hint 1</summary>

`--python 3.11` makes uv download 3.11 if needed. `--isolated` uses a temporary
environment, so your `.venv` stays on 3.15. ruff's `UP` rules read
`requires-python` too: they only suggest syntax that all your supported versions
understand.

</details>

## Task 7.4 — A pre-commit hook everyone can use

Store a `pre-commit` hook in a committed `.githooks/` directory that runs the
format check, ruff and mypy, and point git at it.

- [ ] `git config core.hooksPath` prints `.githooks`

<details class="solution">
<summary>Solution</summary>

`.githooks/pre-commit`:

```sh
{{#include ../../solutions/python/07-code-quality/.githooks/pre-commit}}
```

```sh
chmod +x .githooks/pre-commit
git config core.hooksPath .githooks
git add -A && git commit -m "Add ruff, strict mypy and a pre-commit hook"
```

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify python 7
```

</div>

## Going further

- The [pre-commit](https://pre-commit.com) framework is popular in Python
  projects: it manages hook tools in their own environments.
- Try [pyright](https://microsoft.github.io/pyright/) or Astral's `ty` alongside
  mypy and compare what they find.

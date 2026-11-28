# Stage 2 — Git repository & project layout

<div class="stage-goal">

**Goal:** a git repository with a `pyproject.toml` describing the project, the
package in a `src/` layout, a lockfile, a license and a README, pushed to GitHub.

**Why it matters:** `pyproject.toml` is the standard ([PEP 621](https://peps.python.org/pep-0621/))
that every modern Python tool reads. The `src/` layout prevents a classic bug:
tests that pass against your *working directory* but not against the
*installed* package.

</div>

## Task 2.1 — Initialize the repository

Create a git repository on branch `main` with a `.gitignore` for Python and an
`.editorconfig`.

- [ ] `.gitignore` ignores `.venv/`, `__pycache__/` and `dist/`

<details class="solution">
<summary>Solution</summary>

```sh
git init -b main
```

`.gitignore`:

```gitignore
{{#include ../../solutions/python/02-project-init/.gitignore}}
```

`.editorconfig`:

```ini
{{#include ../../solutions/python/02-project-init/.editorconfig}}
```

</details>

## Task 2.2 — License it

Python projects mostly use MIT, BSD or Apache-2.0. Add the full text as
`LICENSE`.

- [ ] `LICENSE` contains the full text

## Task 2.3 — Create the project

Create a library project with uv, then make `pyproject.toml` honest:

- a real `description` and `license` (an SPDX expression),
- `license-files` pointing at your `LICENSE`,
- `requires-python` set to the **oldest Python still maintained**, not the one you
  develop with,
- **no personal data you don't want published**: uv copies your git name and
  email into `authors`, and they will appear on PyPI.

Then create the environment and lockfile with `uv sync`, and append `uv sync` to
the dev container's `postCreateCommand`.

- [ ] `src/slug/__init__.py` exists and `uv run python -c "import slug"` works
- [ ] `uv.lock` exists

<details class="hint">
<summary>Hint 1</summary>

`uv init --lib --name slug .` creates `pyproject.toml`, `src/slug/__init__.py`,
`src/slug/py.typed` (more on that in stage 3) and a `[build-system]` table using
uv's build backend.

</details>

<details class="hint">
<summary>Hint 2 — what's a build backend?</summary>

Installing a project means building it into a *wheel* first. The
`[build-system]` table names the tool that does it (`uv_build` here, or
hatchling, setuptools, flit-core…), so that *any* installer (pip, uv, Poetry)
can build your project without knowing your workflow.

</details>

<details class="hint">
<summary>Hint 3 — why the src/ layout?</summary>

With `slug/` at the repository root, `import slug` in your tests picks up the
directory directly, even if packaging is broken. Under `src/`, Python only finds
the package after it's *installed* (uv installs it into `.venv` in editable mode),
so your tests exercise what users will get.

</details>

<details class="solution">
<summary>Solution</summary>

```sh
uv init --lib --name slug .
$EDITOR pyproject.toml
uv sync
uv run python -c "import slug; print(slug.__doc__)"
```

`pyproject.toml`:

```toml
{{#include ../../solutions/python/02-project-init/pyproject.toml}}
```

`uv sync` created `.venv/` (ignored) and `uv.lock` (committed). The lockfile
records the exact version of every package in the environment, for every
platform, so `uv sync` gives every contributor and CI the same environment.

</details>

## Task 2.4 — README, commit, publish

Write a short `README.md`, commit everything (including `uv.lock`), and push to
a new public GitHub repository.

- [ ] `git remote get-url origin` points to your repository
- [ ] `.venv/` is not committed

<details class="solution">
<summary>Solution</summary>

````markdown
{{#include ../../solutions/python/02-project-init/README.md}}
````

```sh
git add -A
git commit -m "Create Python project with src layout"
gh auth login
gh repo create slug --public --source . --push
```

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify python 2
```

</div>

## Going further

- Read the [Python Packaging User Guide](https://packaging.python.org/en/latest/)
  on [writing pyproject.toml](https://packaging.python.org/en/latest/guides/writing-pyproject-toml/).
- Compare with `hatch new` or `poetry new`: the files differ, but the standard
  `[project]` table is the same.

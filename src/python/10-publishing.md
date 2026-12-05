# Stage 10 — Packaging & publishing

<div class="stage-goal">

**Goal:** a unique distribution name, complete metadata, a wheel and an sdist you
have inspected, a release candidate uploaded to **TestPyPI**, and your package
installed from there by a separate project, with dependencies still coming from
PyPI.

**Why it matters:** a version can never be uploaded twice, even after you delete
it, so packaging carefully is part of the job. TestPyPI is a separate copy of
PyPI made for rehearsals and for learning projects like this one: the Python
Packaging User Guide asks that tutorial packages go there, not to the real
index. This book never publishes `slug` on PyPI.

</div>

## Task 10.1 — A unique name

Distribution names on PyPI are first-come, first-served, and `slug` is taken.
Rename the *distribution* to `yourhandle-slug`, but keep the *import name*
`slug`.

- [ ] `uv sync` works and `import slug` still works
- [ ] `slug --version` still works

<details class="hint">
<summary>Hint 1 — two names</summary>

The distribution name (`pip install yourhandle-slug`) and the import name
(`import slug`) are independent. uv's build backend derives the module from the
project name unless you tell it otherwise: `[tool.uv.build-backend] module-name = "slug"`.

</details>

<details class="hint">
<summary>Hint 2 — what broke</summary>

`importlib.metadata.version("slug")` looks up the *distribution*, which is now
called `yourhandle-slug`. Your CLI tests catch this. Keep the name in one
constant.

</details>

## Task 10.2 — Metadata

Add what PyPI displays and users search for: `keywords`, `classifiers`
(including every supported Python version and `Typing :: Typed`), and
`[project.urls]`. Remove placeholder `authors` data you don't want published.
Mark this version as a **release candidate**, `0.1.0rc1`: stage 11 publishes the
real `0.1.0`, and a version you upload now can never be uploaded again.

Keep the README's install instructions pointing at git: the package won't be on
PyPI.

- [ ] every classifier comes from [the official list](https://pypi.org/classifiers/)
- [ ] `uv version --short` prints `0.1.0rc1`

<details class="solution">
<summary>Solution for 10.1 and 10.2</summary>

`pyproject.toml`:

```toml
{{#include ../../solutions/python/10-publishing/pyproject.toml}}
```

In `src/slug/cli.py`:

```python
# The distribution (what pip installs) is not called like the import package.
_DISTRIBUTION = "yourhandle-slug"
...
version=f"%(prog)s {version(_DISTRIBUTION)}"
```

`license = "MIT"` with `license-files` is the modern form
([PEP 639](https://peps.python.org/pep-0639/)). Don't also add a
`License ::` classifier: it's deprecated, and the two would disagree.

</details>

## Task 10.3 — Build and inspect

Build both distribution formats and look inside before anyone else does:

- a **wheel** (`.whl`) is ready to install: files are just unpacked into place,
- an **sdist** (`.tar.gz`) is the source, built on the user's machine when no
  wheel fits. Downstream packagers (Linux distributions, conda-forge) start from it,
  so it should contain your tests.

- [ ] the wheel contains `slug/py.typed` and the license
- [ ] the sdist contains `tests/`, and the tests pass when run from the unpacked sdist
- [ ] `uvx twine check --strict dist/*` passes

<details class="hint">
<summary>Hint 1</summary>

`uv build` writes both to `dist/`. A wheel is a zip file (`unzip -l`), an sdist
a tarball (`tar -tzf`). `source-include` under `[tool.uv.build-backend]` adds
files to the sdist.

</details>

<details class="solution">
<summary>Solution</summary>

```console
$ uv build
Successfully built dist/yourhandle_slug-0.1.0rc1.tar.gz
Successfully built dist/yourhandle_slug-0.1.0rc1-py3-none-any.whl
$ unzip -l dist/*.whl
  slug/__init__.py  slug/__main__.py  slug/_core.py  slug/cli.py  slug/py.typed
  yourhandle_slug-0.1.0rc1.dist-info/licenses/LICENSE
  yourhandle_slug-0.1.0rc1.dist-info/entry_points.txt  ...METADATA  ...RECORD  ...WHEEL
$ tar -tzf dist/*.tar.gz | grep tests
yourhandle_slug-0.1.0rc1/tests/test_cli.py ...
$ uvx twine check --strict dist/*
Checking dist/yourhandle_slug-0.1.0rc1-py3-none-any.whl: PASSED
Checking dist/yourhandle_slug-0.1.0rc1.tar.gz: PASSED
```

`py3-none-any` in the wheel name means "any Python 3, no compiled code, any
platform": one wheel serves everyone.

</details>

## Task 10.4 — Publish to TestPyPI

1. Create an account on [test.pypi.org](https://test.pypi.org) (it is separate
   from PyPI) and enable 2FA.
2. Create an API token there.
3. Declare TestPyPI as an index in `pyproject.toml` (with `explicit = true`, so
   nothing is installed from it by accident), then build and publish to it.

- [ ] `https://test.pypi.org/project/yourhandle-slug/` exists

<details class="solution">
<summary>Solution</summary>

The index is already in the `pyproject.toml` above (`[[tool.uv.index]]` named
`testpypi`).

```sh
rm -rf dist && uv build
uv publish --index testpypi --token pypi-AgENdGVzdC5weXBpLm9yZw...
```

The token is passed on the command line or with the `UV_PUBLISH_TOKEN`
environment variable, and never written into a file in the repository. Uploaded a
broken candidate? Bump it (`uv version 0.1.0rc2`): a filename can never be
reused, even after deleting.

</details>

## Task 10.5 — Be your own first user

Create a separate project `blog-permalinks` that prints slugified permalinks, and
install your package three ways, one at a time:

1. from **TestPyPI**: only `yourhandle-slug` should come from there, while its
   dependency `anyascii` must still come from PyPI (TestPyPI doesn't have it!),
   and uv picks the release candidate because it's the only version there,
2. from **git**, pinned to a tag or commit,
3. from your **local checkout**.

Also install the CLI as a global tool from your checkout, the way users will
from git: `uv tool install .`, then `slug --version` from
anywhere. (`uv tool uninstall yourhandle-slug` removes it.)

- [ ] `uv run main.py` works with each source

<details class="hint">
<summary>Hint 1 — the classic TestPyPI trap</summary>

`pip install --index-url https://test.pypi.org/simple/ yourhandle-slug` fails:
TestPyPI has your package but not `anyascii`. The usual workaround,
`--extra-index-url`, mixes the two indexes for *every* package, which opens the
door to "dependency confusion" attacks. uv can pin a single package to an index
with `[tool.uv.sources]`.

</details>

<details class="solution">
<summary>Solution</summary>

`pyproject.toml` of the consumer:

```toml
{{#include ../../solutions/python/consumer/pyproject.toml}}
```

`main.py`:

```python
{{#include ../../solutions/python/consumer/main.py}}
```

```console
$ uv run main.py
/blog/hello-world
/blog/creme-brulee-a-recipe
/blog/python-3-15-is-here
```

</details>

## Check your work

<div class="checkpoint">

From your `slug` project:

```sh
git add -A && git commit -m "Prepare the package for publishing"
shipwright-verify python 10
```

</div>

## Going further

- Read the [Packaging Python Projects](https://packaging.python.org/en/latest/tutorials/packaging-projects/)
  tutorial: the same steps with pip, build and twine.
- Packages with compiled extensions need one wheel per platform:
  [cibuildwheel](https://cibuildwheel.pypa.io) builds them in CI.

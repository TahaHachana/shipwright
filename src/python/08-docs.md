# Stage 8 — Documentation & community files

<div class="stage-goal">

**Goal:** docstrings that read well in `help()` and editors, a README that sells
and teaches the project, a changelog ready for the first release, and the files
that tell people how to contribute and report security issues.

**Why it matters:** your README becomes your package's page on the package
index. Documentation decides whether anyone uses your package. Community files
decide whether they contribute. See [Open source hygiene](../common/open-source-hygiene.md).

</div>

## Task 8.1 — Read your docs like a user

```sh
uv run python -m pydoc slug
uv run python -c "import slug; help(slug.slugify)"
```

Every public name should have a docstring, and ruff's `D` rules (stage 7) keep
them consistent.

- [ ] the docstrings answer: what does it do, what can go wrong, what does an example look like?

## Task 8.2 — Rewrite the README

Turn the stage 2 README into a real front page: name and pitch, an example,
**Install the CLI** (`uv tool install` / `pipx`), **Use the CLI**, **Use the
library** (`uv add` / `pip install` and a short example), **Supported Python
versions**, **Contributing**, **License**. Until stage 10 you can only install
from git.

- [ ] the Python example runs as-is

<details class="hint">
<summary>Hint 1</summary>

The README becomes the project description on the package index
(`readme = "README.md"`), which renders it without your repository around it. Use absolute URLs for links
and images that should work there.

</details>

<details class="solution">
<summary>Solution</summary>

````markdown
{{#include ../../solutions/python/08-docs/README.md}}
````

</details>

## Task 8.3 — Changelog and community files

Create `CHANGELOG.md` ([Keep a Changelog](https://keepachangelog.com), everything
under `## [Unreleased]`), `CONTRIBUTING.md` (the uv workflow, hooks and checks),
`CODE_OF_CONDUCT.md` and `SECURITY.md`. Enable **Private vulnerability
reporting** in the repository settings.

- [ ] GitHub's *Insights → Community Standards* page is (almost) all green

<details class="solution">
<summary>Solution</summary>

`CHANGELOG.md`:

````markdown
{{#include ../../solutions/python/08-docs/CHANGELOG.md}}
````

`CONTRIBUTING.md`:

````markdown
{{#include ../../solutions/python/08-docs/CONTRIBUTING.md}}
````

`CODE_OF_CONDUCT.md` and `SECURITY.md` are the same as in the
[Rust track](../rust/08-docs.md#task-84--contributing-conduct-security).

```sh
git add -A && git commit -m "Add contributor documentation and changelog"
git push
```

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify python 8
```

</div>

## Going further

- Generate an API reference site with [MkDocs](https://www.mkdocs.org) +
  [mkdocstrings](https://mkdocstrings.github.io), or Sphinx, and host it on
  GitHub Pages or [Read the Docs](https://readthedocs.org).

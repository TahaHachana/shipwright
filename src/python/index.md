# Python track

In this track you build `slug` in Python and ship it: a typed package on
[PyPI](https://pypi.org) (rehearsed on TestPyPI first), a CLI anyone can install
with `uv tool install` or `pipx`, CI across five Python versions and three
operating systems, and a maintenance routine.

Python packaging has a reputation for being confusing, mostly because there are
many tools and decades of history. This track uses one modern, fast tool for
almost everything, [uv](https://docs.astral.sh/uv/), and explains the standards
underneath it (`pyproject.toml`, wheels, sdists, dependency groups). The
knowledge carries over to pip, Poetry, Hatch or PDM.

## Before you start

You should be comfortable with basic Python: functions, classes, exceptions,
modules and imports. Type hints help: we use them throughout. If not, the
[official tutorial](https://docs.python.org/3/tutorial/) is enough.

You need git, a GitHub account, and either a container engine with the dev
container CLI (see [the background chapter](../common/devcontainers.md)) or
[uv](https://docs.astral.sh/uv/getting-started/installation/) installed natively.
You don't need a system Python: uv downloads the one you pin.

## The ecosystem at a glance

| Concern | Python tool |
|---------|-------------|
| Interpreter pin | `.python-version`, installed by uv |
| Environments, dependencies, build, publish | [uv](https://docs.astral.sh/uv/) (alternatives: pip + venv, Poetry, Hatch, PDM) |
| Manifest / lockfile | `pyproject.toml` / `uv.lock` |
| Build backend | `uv_build` (alternatives: hatchling, setuptools, flit-core) |
| Formatter / linter | [ruff](https://docs.astral.sh/ruff/) |
| Type checker | [mypy](https://mypy.readthedocs.io) (alternative: pyright) |
| Test framework | [pytest](https://docs.pytest.org), plus doctests |
| Package index | [PyPI](https://pypi.org), with [TestPyPI](https://test.pypi.org) for practice |
| Distributions | wheels (built) and sdists (source) |

## Stages

| # | Stage | You will learn |
|---|-------|----------------|
| 1 | [Isolated dev environment](01-dev-environment.md) | dev containers, uv, `.python-version` |
| 2 | [Git repository & project layout](02-project-init.md) | `pyproject.toml`, the `src/` layout, build backends, `uv.lock` |
| 3 | [The library](03-library.md) | keyword-only APIs, exception hierarchies, type hints, docstrings |
| 4 | [Tests](04-unit-tests.md) | pytest, parametrize, dependency groups, doctests |
| 5 | [Using libraries](05-dependencies.md) | version specifiers, the lockfile, license compatibility, git & path sources |
| 6 | [The CLI & integration tests](06-cli.md) | `argparse`, entry points, `python -m`, exit codes |
| 7 | [Code quality](07-code-quality.md) | ruff, mypy strict, testing the oldest Python, git hooks |
| 8 | [Documentation & community files](08-docs.md) | README, CHANGELOG, CONTRIBUTING, SECURITY |
| 9 | [Continuous integration](09-ci.md) | GitHub Actions, `setup-uv`, a Python-version matrix |
| 10 | [Packaging & publishing](10-publishing.md) | metadata, wheels & sdists, TestPyPI, consuming your package |
| 11 | [Releasing](11-release.md) | SemVer, tags, trusted publishing to PyPI, attestations |
| 12 | [Maintenance](12-maintenance.md) | Dependabot, templates, the issue → PR → release loop |

The reference solution for each stage is in
[`solutions/python/`](https://github.com/TahaHachana/shipwright/tree/main/solutions/python).
Compare snapshots with `diff -r` to see exactly what a stage changes.

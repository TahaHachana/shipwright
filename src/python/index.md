# Python track (coming soon)

This track is planned but not written yet. It will build the same
[`slug` project](../spec/slug.md) as every other track, through the same twelve
stages, the Python way.

| # | Stage | What it will cover in Python |
|---|-------|------------------------------|
| 1 | Isolated environment | dev container with [uv](https://docs.astral.sh/uv/); `.python-version` and virtual environments |
| 2 | Repository & layout | `pyproject.toml`, the `src/` layout, build backends |
| 3 | Library | a typed public API, keyword-only options, exceptions, `__all__` |
| 4 | Unit tests | [pytest](https://docs.pytest.org), parametrized tests from the spec vectors, doctests |
| 5 | Using libraries | dependency specifiers, `uv.lock`; a licensing lesson: `Unidecode` is GPL, `anyascii` is ISC |
| 6 | CLI & integration tests | `argparse`, console-script entry points, testing with `subprocess` |
| 7 | Code quality | [ruff](https://docs.astral.sh/ruff/) for linting and formatting, mypy/pyright, `requires-python` |
| 8 | Docs & community | docstrings, MkDocs or Sphinx, the usual community files |
| 9 | CI | `astral-sh/setup-uv`, a matrix over Python versions and OSes |
| 10 | Packaging | sdists and wheels, `uv build`, TestPyPI first |
| 11 | Release | trusted publishing to PyPI from GitHub Actions, attestations |
| 12 | Maintenance | Dependabot/Renovate for `uv.lock`, deprecation warnings, yanking |

Until then, the [Rust track](../rust/index.md) shows the complete format, and the
[ecosystem cheat sheet](../appendix/ecosystem-matrix.md) compares the tools.

**Want to help write it?** See [Contributing a track](../appendix/contributing.md).

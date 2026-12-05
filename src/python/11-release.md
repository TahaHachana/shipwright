# Stage 11 — Releasing

<div class="stage-goal">

**Goal:** version 0.1.0: a dated changelog section, an annotated tag, and a
workflow that builds once, publishes to TestPyPI with **trusted publishing** (no
token anywhere), and creates a GitHub Release with the same files, notes and
checksums.

**Why it matters:** a long-lived PyPI token in a CI secret is a common way
packages get hijacked. Trusted publishing replaces it with short-lived
credentials that PyPI only issues to *your* workflow, for *your* project. Read
[Versions, changelogs and releases](../common/semver-and-changelogs.md) first.

</div>

## Task 11.1 — Changelog

The version lives in `pyproject.toml` (`uv version` shows and bumps it). Set it
to the final `0.1.0` with `uv version 0.1.0`. Rename `## [Unreleased]` to `## [0.1.0] - YYYY-MM-DD`, add a
fresh `## [Unreleased]`, and update the links.

- [ ] `uv version --short` prints `0.1.0`
- [ ] `CHANGELOG.md` has a dated `0.1.0` section

<details class="solution">
<summary>Solution</summary>

````markdown
{{#include ../../solutions/python/11-release/CHANGELOG.md}}
````

</details>

## Task 11.2 — Configure trusted publishing

On [test.pypi.org](https://test.pypi.org), open your project `yourhandle-slug`
(stage 10 created it) and under *Manage → Publishing* add a **trusted
publisher**: your GitHub user, the repository, the workflow file name
`release.yml`, and the environment name `testpypi`.

In your GitHub repository, create the environment `testpypi` (*Settings →
Environments*). Optionally require your approval for each deployment.

Everything here works the same on the real PyPI, which is what you'd use for a
project of your own: the trusted publisher goes on pypi.org, and the workflow
drops one line. This book stays on TestPyPI, where tutorial packages belong.

- [ ] TestPyPI lists the trusted publisher

<details class="hint">
<summary>Hint 1 — how it works</summary>

The workflow asks GitHub for a signed OIDC token saying "this is
workflow `release.yml` in repo `you/slug`, environment `testpypi`". TestPyPI checks it
against the publisher you registered and hands back a token valid for a few
minutes. No secret is ever stored. See the
[PyPI docs](https://docs.pypi.org/trusted-publishers/).

</details>

## Task 11.3 — The release workflow

Create `.github/workflows/release.yml`, triggered by a `vX.Y.Z` tag, with three
jobs:

1. **build**: check that the tag matches `uv version --short`, run the tests,
   `uv build`, `twine check`, and upload `dist/` as an artifact,
2. **testpypi**: in the `testpypi` environment with `id-token: write`, publish the
   artifact with [`pypa/gh-action-pypi-publish`](https://github.com/pypa/gh-action-pypi-publish)
   (its `repository-url` input points it at TestPyPI),
3. **github-release**: with `contents: write`, create the release with notes from
   the changelog, the distributions, and `SHA256SUMS`.

- [ ] the workflow is committed and pushed **before** you tag

<details class="hint">
<summary>Hint 1 — build once</summary>

Build in one job and pass the files along as an artifact. What's on TestPyPI and on
the GitHub release are then byte-for-byte the same files, and the job holding
publishing credentials never runs your build or tests.

</details>

<details class="solution">
<summary>Solution</summary>

`.github/workflows/release.yml`:

```yaml
{{#include ../../solutions/python/11-release/.github/workflows/release.yml}}
```

The PyPA action also uploads **attestations** ([PEP 740](https://peps.python.org/pep-0740/)):
signed statements, visible on the package index, that the files were built by this workflow
from this repository.

</details>

## Task 11.4 — Tag and release

Commit everything, make sure CI is green, then tag `v0.1.0` (annotated) and push
the tag. Watch the workflow, then run your CLI from TestPyPI.

- [ ] the GitHub release has the wheel, the sdist and `SHA256SUMS`
- [ ] `https://test.pypi.org/project/yourhandle-slug/0.1.0/` exists

<details class="solution">
<summary>Solution</summary>

```sh
git add -A && git commit -m "Release 0.1.0"
git push && gh run watch                    # CI green?
git tag -a v0.1.0 -m "v0.1.0"
git push origin v0.1.0
gh run watch                                # the Release workflow
uvx --index https://test.pypi.org/simple/ --from yourhandle-slug slug --version
```

uv looks for each package on TestPyPI first and falls back to PyPI, where
`anyascii` lives. That's fine for a one-off command, but anyone could upload an
`anyascii` to TestPyPI: in a project, pin the index per package as in stage 10.

A release went wrong after the upload? You can't replace the files. *Yank* the
version on the index (installers then skip it unless it's pinned exactly) and release
0.1.1.

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify python 11
```

</div>

## Going further

- Automate version bumps and changelogs with
  [release-please](https://github.com/googleapis/release-please).
- Verify the attestations of a release: `gh attestation verify` or TestPyPI's
  *Provenance* view on each file.

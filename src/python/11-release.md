# Stage 11 — Releasing

<div class="stage-goal">

**Goal:** version 0.1.0: a dated changelog section, an annotated tag, and a
workflow that builds once, publishes to PyPI with **trusted publishing** (no
token anywhere), and creates a GitHub Release with the same files, notes and
checksums.

**Why it matters:** a long-lived PyPI token in a CI secret is a common way
packages get hijacked. Trusted publishing replaces it with short-lived
credentials that PyPI only issues to *your* workflow, for *your* project. Read
[Versions, changelogs and releases](../common/semver-and-changelogs.md) first.

</div>

## Task 11.1 — Changelog

The version lives in `pyproject.toml` (`uv version` shows and bumps it). It's
already `0.1.0`. Rename `## [Unreleased]` to `## [0.1.0] - YYYY-MM-DD`, add a
fresh `## [Unreleased]`, and update the links.

- [ ] `CHANGELOG.md` has a dated `0.1.0` section

<details class="solution">
<summary>Solution</summary>

````markdown
{{#include ../../solutions/python/11-release/CHANGELOG.md}}
````

</details>

## Task 11.2 — Configure trusted publishing

On [pypi.org](https://pypi.org) (the real one now): log in, enable 2FA, then
under *Your account → Publishing* add a **pending publisher** for the project
`yourhandle-slug`. A pending publisher lets the *first* upload create the
project. Enter your GitHub user, the repository, the workflow file name
`release.yml`, and the environment name `pypi`.

In your GitHub repository, create the environment `pypi` (*Settings →
Environments*). Optionally require your approval for each deployment.

- [ ] PyPI lists the pending publisher

<details class="hint">
<summary>Hint 1 — how it works</summary>

The workflow asks GitHub for a signed OIDC token saying "this is
workflow `release.yml` in repo `you/slug`, environment `pypi`". PyPI checks it
against the publisher you registered and hands back a token valid for a few
minutes. No secret is ever stored. See the
[PyPI docs](https://docs.pypi.org/trusted-publishers/).

</details>

## Task 11.3 — The release workflow

Create `.github/workflows/release.yml`, triggered by a `vX.Y.Z` tag, with three
jobs:

1. **build**: check that the tag matches `uv version --short`, run the tests,
   `uv build`, `twine check`, and upload `dist/` as an artifact,
2. **pypi**: in the `pypi` environment with `id-token: write`, publish the
   artifact with [`pypa/gh-action-pypi-publish`](https://github.com/pypa/gh-action-pypi-publish),
3. **github-release**: with `contents: write`, create the release with notes from
   the changelog, the distributions, and `SHA256SUMS`.

- [ ] the workflow is committed and pushed **before** you tag

<details class="hint">
<summary>Hint 1 — build once</summary>

Build in one job and pass the files along as an artifact. What's on PyPI and on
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
signed statements, visible on PyPI, that the files were built by this workflow
from this repository.

</details>

## Task 11.4 — Tag and release

Commit everything, make sure CI is green, then tag `v0.1.0` (annotated) and push
the tag. Watch the workflow, then install your package from the real index.

Publishing to PyPI is optional in this book: your name will be there for good.
Without it, delete the `pypi` job and keep the GitHub release.

- [ ] the GitHub release has the wheel, the sdist and `SHA256SUMS`
- [ ] `uvx --from yourhandle-slug slug --version` prints `slug 0.1.0` (if you published)

<details class="solution">
<summary>Solution</summary>

```sh
git add -A && git commit -m "Release 0.1.0"
git push && gh run watch                    # CI green?
git tag -a v0.1.0 -m "v0.1.0"
git push origin v0.1.0
gh run watch                                # the Release workflow
uvx --from yourhandle-slug slug --version
```

A release went wrong after the upload? You can't replace the files. *Yank* the
version on PyPI (installers then skip it unless it's pinned exactly) and release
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
- Verify the attestations of a release: `gh attestation verify` or PyPI's
  *Provenance* view on each file.

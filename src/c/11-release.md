# Stage 11 — Releasing

<div class="stage-goal">

**Goal:** version 0.1.0: a dated changelog section, an annotated tag, and a GitHub
Release with a source tarball, binary install trees for Linux, macOS and Windows,
and checksums.

**Why it matters:** C libraries reach most users through packagers, and packagers
start from your **source tarball**. Binary archives serve everyone else. Both
must be built from exactly the tagged commit. Read
[Versions, changelogs and releases](../common/semver-and-changelogs.md) first.

</div>

## Task 11.1 — Changelog

The version lives in `project(slug VERSION 0.1.0)`. It's also in the man page
header, so keep them in sync. Rename `## [Unreleased]` to `## [0.1.0] - YYYY-MM-DD`,
add a fresh `## [Unreleased]`, and update the links.

- [ ] `CHANGELOG.md` has a dated `0.1.0` section

## Task 11.2 — The release workflow

Create `.github/workflows/release.yml`, triggered by a `vX.Y.Z` tag:

1. **source**: check the tag matches `project(VERSION)`, then `git archive` the tag
   into `slug-0.1.0.tar.gz`,
2. **binaries**: on Linux, macOS and Windows, build Release, run the tests,
   `cmake --install` into `slug-v0.1.0-<platform>/` and archive it,
3. **release**: checksums, notes from the changelog, `gh release create`.

- [ ] the workflow is committed and pushed **before** you tag

<details class="hint">
<summary>Hint 1 — why your own source tarball?</summary>

GitHub's automatic "Source code" archives are generated on the fly. A
`git archive` of the tag, attached to the release and listed in `SHA256SUMS`, is a
fixed file that packagers can pin by hash.

</details>

<details class="hint">
<summary>Hint 2 — rehearse locally</summary>

In a scratch clone: tag, `git archive`, unpack the tarball somewhere else, and
build and test *from the tarball*. Anything missing from git is missing from your
release.

</details>

<details class="solution">
<summary>Solution</summary>

`.github/workflows/release.yml`:

```yaml
{{#include ../../solutions/c/11-release/.github/workflows/release.yml}}
```

</details>

## Task 11.3 — Tag and release

```sh
git add -A && git commit -m "Release 0.1.0"
git push && gh run watch                    # CI green?
git tag -a v0.1.0 -m "v0.1.0"
git push origin v0.1.0
gh run watch                                # the Release workflow
```

- [ ] the release has a source tarball, three binary archives and `SHA256SUMS`

The Linux binaries link to the runner's glibc and won't run on much older
distributions. That's one reason Linux users usually get C programs from their
distribution, built from your source tarball.

## Check your work

<div class="checkpoint">

```sh
shipwright-verify c 11
```

</div>

## Going further

- Sign the source tarball (`gpg --detach-sign`) or add
  [artifact attestations](https://docs.github.com/en/actions/security-for-github-actions/using-artifact-attestations).
- Build fully static Linux binaries with musl (Alpine containers) for maximum
  portability.

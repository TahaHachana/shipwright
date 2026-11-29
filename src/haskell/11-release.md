# Stage 11 — Releasing

<div class="stage-goal">

**Goal:** version 0.1.0.0, released properly: a dated changelog section, an
annotated tag, a GitHub Release with binaries for Linux, macOS and Windows and
their checksums, and the package and its documentation published on Hackage,
all by a workflow triggered by the tag.

**Why it matters:** most users of a CLI don't have GHC installed. A release page
with binaries is how they get your tool, and Hackage is how Haskell programmers
get your library. A consistent, automated process is how you release often
without mistakes. Read
[Versions, changelogs and releases](../common/semver-and-changelogs.md) first.

</div>

## Task 11.1 — Understand the version

Haskell packages follow the [Package Versioning Policy](https://pvp.haskell.org),
not SemVer. A version has (at least) four components, `A.B.C.D`:

| Change | Bump | Example |
|--------|------|---------|
| breaking: removing or changing an export, changing behaviour | **major**: `A.B` | 0.1.0.0 → 0.2.0.0 (or 1.0.0.0) |
| backwards-compatible addition: a new function, a new module | **minor**: `C` | 0.1.0.0 → 0.1.1.0 |
| everything else: bug fixes, docs, performance | **patch**: `D` | 0.1.0.0 → 0.1.0.1 |

Your package has said `0.1.0.0` since stage 2, and nothing has been released
yet, so 0.1.0.0 it is.

- [ ] you can say why `^>=0.1` in a user's `build-depends` keeps working after
      0.1.1.0, but not after 0.2.0.0

<details class="hint">
<summary>Hint 1 — two major numbers</summary>

The PVP's major version is `A.B`: `0.1`, `0.2` and `1.0` are all major versions.
That's why `^>=0.1.0.0` means `>=0.1.0.0 && <0.2`, and why Haskell packages can
make breaking changes without reaching 1.0. Many stay at `0.x` for years. `A` is
free for "a big new era" if you want one.

</details>

## Task 11.2 — Changelog

Rename `## [Unreleased]` to `## [0.1.0.0] - YYYY-MM-DD` (today), add a fresh empty
`## [Unreleased]` above it, and update the links at the bottom.

- [ ] `CHANGELOG.md` has a dated `0.1.0.0` section and an empty `Unreleased` section

<details class="solution">
<summary>Solution</summary>

````markdown
{{#include ../../solutions/haskell/11-release/CHANGELOG.md}}
````

</details>

## Task 11.3 — The release workflow

Create `.github/workflows/release.yml`, triggered by pushing a tag `vA.B.C.D`,
that:

1. fails early if the tag doesn't match the version in the `.cabal` file,
2. builds the `slug` executable on Linux, macOS and Windows,
3. packages each with the README, changelog and license (`.tar.gz`, or `.zip`
   on Windows),
4. creates the GitHub Release with the changelog section as notes, all
   archives, and a `SHA256SUMS` file,
5. publishes the package and its documentation on Hackage.

Only the release job needs `contents: write`. The Hackage token is a secret.

- [ ] the workflow file is committed and pushed **before** you tag
- [ ] a `HACKAGE_TOKEN` secret exists in a `hackage` environment

<details class="hint">
<summary>Hint 1 — structure</summary>

Four jobs chained with `needs:`: `check` → `build` (a matrix over the three
OSes) → `release` → `hackage`. Builds hand their archives to the release job with
`actions/upload-artifact` / `actions/download-artifact`. Publishing to Hackage
comes last, because it's the step you can't undo.

</details>

<details class="hint">
<summary>Hint 2 — building the binary</summary>

`cabal build exe:slug`, then `cabal list-bin exe:slug` prints the path of the
built executable. `cabal configure --enable-executable-stripping` makes it
smaller. `$GITHUB_REF_NAME` is the tag name (`v0.1.0.0`), and
`${GITHUB_REF_NAME#v}` strips the `v`.

</details>

<details class="hint">
<summary>Hint 3 — the secret</summary>

Create an [environment](https://docs.github.com/en/actions/managing-workflow-runs-and-deployments/managing-deployments/managing-environments-for-deployment)
named `hackage` in your repository settings, add the token there as
`HACKAGE_TOKEN`, and set `environment: hackage` on the job. You can also require
your approval before the job runs: a last look before an upload that can't be
undone.

</details>

<details class="solution">
<summary>Solution</summary>

```yaml
{{#include ../../solutions/haskell/11-release/.github/workflows/release.yml}}
```

`--publish` makes these real uploads, not candidates. Hackage builds the
documentation itself too, but that can take hours and sometimes fails for
reasons outside your control. Uploading it yourself makes it available
immediately.

</details>

## Task 11.4 — Tag and release

Commit everything, make sure CI is green on `main`, then create an **annotated**
tag `v0.1.0.0` and push it. Watch the release workflow, then check the release page
and Hackage: download a binary for your OS and verify its checksum.

- [ ] `git cat-file -t v0.1.0.0` prints `tag` (annotated, not lightweight)
- [ ] the GitHub release has 3 archives and `SHA256SUMS`
- [ ] `https://hackage.haskell.org/package/yourhandle-slug` shows 0.1.0.0 with its documentation

<details class="solution">
<summary>Solution</summary>

```sh
git add -A && git commit -m "Release 0.1.0.0"
git push && gh run watch                     # CI green?
git tag -a v0.1.0.0 -m "v0.1.0.0"
git push origin v0.1.0.0
gh run watch                                 # the Release workflow
gh release view v0.1.0.0

# verify a download
gh release download v0.1.0.0 -p 'slug-v0.1.0.0-x86_64-linux.tar.gz' -p SHA256SUMS
sha256sum --check --ignore-missing SHA256SUMS
```

The workflow failed *before* the Hackage job? Fix it on `main`, then delete and
recreate the tag, **only** because nothing was published yet:
`git push --delete origin v0.1.0.0 && git tag -d v0.1.0.0`. Once a version is on
Hackage, it's there forever: release 0.1.0.1 instead.

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify haskell 11
```

</div>

## Going further

- The Linux binary links to `libgmp` dynamically, so users need it installed.
  Build a fully static binary in an Alpine container (with musl) to avoid that.
- Sign your tags with SSH or GPG (`git tag -s`) and see the *Verified* badge.
- Add [artifact attestations](https://docs.github.com/en/actions/security-for-github-actions/using-artifact-attestations)
  (`actions/attest-build-provenance`) so users can verify where binaries came from.

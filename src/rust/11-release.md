# Stage 11 — Releasing

<div class="stage-goal">

**Goal:** version 0.1.0, released properly: a dated changelog section, an
annotated tag, and a GitHub Release with notes, prebuilt binaries for Linux,
macOS and Windows, and checksums, all built by a workflow triggered by the tag,
and optionally your crates on crates.io.

**Why it matters:** most users of a CLI don't have a Rust toolchain. A release
page with binaries is how they get your tool. A consistent, automated process is
how you release often without mistakes. Read
[Versions, changelogs and releases](../common/semver-and-changelogs.md) first.

</div>

## Task 11.1 — Decide the version

Your manifest has said `0.1.0` since stage 2, and nothing has been released yet,
so 0.1.0 it is. Before tagging, answer for yourself: what would make the *next*
release 0.1.1, 0.2.0 or 1.0.0?

- [ ] you can explain why the first release is 0.x and not 1.0.0

<details class="hint">
<summary>Hint 1</summary>

1.0.0 is a promise of API stability. Under Cargo's rules, in 0.x the *minor*
number acts as the major one: `0.1` → `0.2` may break users, while `0.1.0` → `0.1.1`
must not.

</details>

## Task 11.2 — Changelog

Rename `## [Unreleased]` to `## [0.1.0] - YYYY-MM-DD` (today), add a fresh empty
`## [Unreleased]` above it, and update the comparison links at the bottom.

- [ ] `CHANGELOG.md` has a dated `0.1.0` section and an empty `Unreleased` section

<details class="solution">
<summary>Solution</summary>

````markdown
{{#include ../../solutions/rust/11-release/CHANGELOG.md}}
````

</details>

## Task 11.3 — The release workflow

Create `.github/workflows/release.yml`, triggered by pushing a tag `vX.Y.Z`,
that:

1. fails early if the tag doesn't match the version in `Cargo.toml`,
2. builds the `slug` binary in release mode for
   `x86_64-unknown-linux-gnu`, `aarch64-apple-darwin` and `x86_64-pc-windows-msvc`,
3. packages each with the README, changelog and licenses (`.tar.gz`, or `.zip`
   on Windows),
4. creates the GitHub Release with the changelog section as notes, all
   archives, and a `SHA256SUMS` file,
5. publishes both crates to crates.io, but only if you opt in (task 11.5).

Only the release job needs `contents: write`.

- [ ] the workflow file is committed and pushed **before** you tag

<details class="hint">
<summary>Hint 1 — structure</summary>

Jobs chained with `needs:`: `check` → `build` (a matrix with `include:`
entries giving `os` and `target`) → `release` → `crates-io`, the last one with
an `if:` on a repository variable. Builds hand their archives to the
release job with `actions/upload-artifact` / `actions/download-artifact`.

</details>

<details class="hint">
<summary>Hint 2 — useful variables</summary>

`$GITHUB_REF_NAME` is the tag name (`v0.1.0`). `${GITHUB_REF_NAME#v}` strips
the `v`. `$RUNNER_OS` is `Linux`, `macOS` or `Windows`. Use `shell: bash` to write
one packaging script for all three OSes.

</details>

<details class="hint">
<summary>Hint 3 — creating the release</summary>

The runner has `gh` preinstalled. Give it `GH_TOKEN: ${{ github.token }}` and run
`gh release create "$GITHUB_REF_NAME" dist/* --notes-file notes.md --verify-tag`.
Extract `notes.md` from the changelog with a few lines of `awk`.

</details>

<details class="solution">
<summary>Solution</summary>

```yaml
{{#include ../../solutions/rust/11-release/.github/workflows/release.yml}}
```

`--locked` makes the build fail if `Cargo.lock` is out of date, so a release
is always built from exactly the committed dependencies. The `crates-io` job is
skipped until you set it up in task 11.5.

</details>

## Task 11.4 — Tag and release

Commit everything, make sure CI is green on `main`, then create an **annotated**
tag `v0.1.0` and push it. Watch the release workflow, then check the release page:
download a binary for your OS and verify its checksum.

- [ ] `git cat-file -t v0.1.0` prints `tag` (annotated, not lightweight)
- [ ] the GitHub release has 3 archives and `SHA256SUMS`

<details class="solution">
<summary>Solution</summary>

```sh
git add -A && git commit -m "Release 0.1.0"
git push && gh run watch                     # CI green?
git tag -a v0.1.0 -m "v0.1.0"
git push origin v0.1.0
gh run watch                                 # the Release workflow
gh release view v0.1.0

# verify a download
gh release download v0.1.0 -p 'slug-v0.1.0-x86_64-unknown-linux-gnu.tar.gz' -p SHA256SUMS
sha256sum --check --ignore-missing SHA256SUMS
```

The workflow failed? Fix it on `main`, then delete and recreate the tag, **only**
because nothing was published yet:
`git push --delete origin v0.1.0 && git tag -d v0.1.0`. Once a release is public,
never move a tag: release 0.1.1 instead.

</details>

## Task 11.5 — Publish to crates.io (optional)

crates.io is happy to host small, working crates, but publishing is optional in
this book: your name stays on it forever, next to the version. If you go ahead,
publish 0.1.0 by hand once, because crates.io only lets you set up trusted
publishing for a crate that already exists. Then let the workflow publish every
later release.

1. Log in to [crates.io](https://crates.io) with GitHub and verify your email.
2. Create an API token (*Account Settings → API Tokens*) with the
   `publish-new` and `publish-update` scopes, restricted to `yourhandle-*`
   crates, and give it a short expiry: you need it once.
3. From the tagged commit, `cargo publish --workspace`.
4. On each crate's *Settings* page, add a **trusted publisher**: your GitHub
   user, the repository, the workflow `release.yml` and the environment
   `crates-io`.
5. In your GitHub repository, create the environment `crates-io` and set the
   repository variable `PUBLISH_TO_CRATES_IO` to `true` (*Settings → Secrets and
   variables → Actions → Variables*).

- [ ] `https://crates.io/crates/yourhandle-slug` shows 0.1.0, and docs.rs has
      built its documentation
- [ ] both crates list the trusted publisher

<details class="hint">
<summary>Hint 1 — the token</summary>

`cargo publish --token "$TOKEN"`, or `cargo login` to store it in
`~/.cargo/credentials.toml`. Either way it never goes into the repository. Once
trusted publishing works, delete the token on crates.io: the workflow gets a
fresh one, valid for minutes, for each release.

</details>

<details class="hint">
<summary>Hint 2 — mistakes</summary>

Published a bad version? `cargo yank --version 0.1.0 yourhandle-slug` stops
*new* projects from picking it. Existing lockfiles keep working. Then publish a
fixed version: you can never overwrite one.

</details>

<details class="solution">
<summary>Solution</summary>

```sh
git switch --detach v0.1.0
cargo publish --workspace --token "$TOKEN"
git switch main
```

`--workspace` publishes the library first, then the CLI that depends on it.
From now on, pushing a tag publishes to crates.io *after* the GitHub release
exists: if publishing fails, the release is still there, and you can re-run the
job.

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify rust 11
```

</div>

## Going further

- Sign your tags with SSH or GPG (`git tag -s`) and see the *Verified* badge.
- Add [artifact attestations](https://docs.github.com/en/actions/security-for-github-actions/using-artifact-attestations)
  (`actions/attest-build-provenance`) so users can verify where binaries came from.
- Replace the hand-written workflow with [cargo-dist](https://opensource.axo.dev/cargo-dist/),
  which also generates shell/PowerShell installers, or automate version bumps and
  changelogs with [release-plz](https://release-plz.dev).
- Add `aarch64-unknown-linux-gnu` (Linux on ARM) to the matrix, using
  `ubuntu-24.04-arm` runners.

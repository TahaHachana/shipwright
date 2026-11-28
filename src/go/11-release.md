# Stage 11 — Releasing

<div class="stage-goal">

**Goal:** version 0.1.0: a dated changelog section, an annotated tag, and a
GitHub Release with notes, prebuilt binaries for Linux, macOS and Windows (amd64
and arm64), and checksums, built by GoReleaser from the tag.

**Why it matters:** `go install` only helps people who have Go. Everyone else
needs a binary. Cross-compiling is trivial in Go (`GOOS=windows go build`), and
GoReleaser turns it into a repeatable, reviewed release process. Read
[Versions, changelogs and releases](../common/semver-and-changelogs.md) first.

</div>

## Task 11.1 — Changelog

In Go, the version lives only in the git tag. There's no version field to bump.
Rename `## [Unreleased]` to `## [0.1.0] - YYYY-MM-DD`, add a fresh empty
`## [Unreleased]` above it, and update the links at the bottom.

- [ ] `CHANGELOG.md` has a dated `0.1.0` section

<details class="solution">
<summary>Solution</summary>

````markdown
{{#include ../../solutions/go/11-release/CHANGELOG.md}}
````

</details>

## Task 11.2 — Configure GoReleaser

Install [GoReleaser](https://goreleaser.com/install/) and create
`.goreleaser.yaml` that:

- runs `go mod tidy -diff` and the tests before building,
- builds `./cmd/slug` for linux, darwin and windows, amd64 and arm64, with
  `CGO_ENABLED=0` and `-trimpath`,
- stamps the version with `-ldflags "-X main.version=v{{ .Version }}"`,
- packages `.tar.gz` (`.zip` on Windows) with README, CHANGELOG and LICENSE,
- writes `SHA256SUMS`,
- leaves the release notes to us (from the changelog, in the workflow).

Try it without publishing anything.

- [ ] `goreleaser check` is happy
- [ ] `goreleaser release --snapshot --clean` fills `dist/` with 6 archives and `SHA256SUMS`

<details class="hint">
<summary>Hint 1</summary>

`goreleaser init` writes a commented starting point. The reference is at
[goreleaser.com/customization](https://goreleaser.com/customization/). Make sure
`dist/` is in `.gitignore`.

</details>

<details class="hint">
<summary>Hint 2 — reproducible builds</summary>

`-trimpath` removes your machine's paths from the binary, and
`mod_timestamp: "{{ .CommitTimestamp }}"` stamps files with the commit time
instead of "now". Together they make the same commit produce the same bytes.

</details>

<details class="solution">
<summary>Solution</summary>

`.goreleaser.yaml`:

```yaml
{{#include ../../solutions/go/11-release/.goreleaser.yaml}}
```

```sh
goreleaser check
goreleaser release --snapshot --clean
ls dist/
```

</details>

## Task 11.3 — The release workflow

Create `.github/workflows/release.yml`, triggered by pushing a tag `vX.Y.Z`, that
extracts this version's section from `CHANGELOG.md` and runs GoReleaser with it as
release notes. Only this job needs `contents: write`.

- [ ] the workflow is committed and pushed **before** you tag

<details class="hint">
<summary>Hint 1</summary>

[`goreleaser/goreleaser-action`](https://github.com/goreleaser/goreleaser-action)
runs GoReleaser. It needs the full git history (`fetch-depth: 0` on checkout)
and `GITHUB_TOKEN` to create the release. Pass the notes with
`--release-notes <file>`.

</details>

<details class="solution">
<summary>Solution</summary>

`.github/workflows/release.yml`:

```yaml
{{#include ../../solutions/go/11-release/.github/workflows/release.yml}}
```

</details>

## Task 11.4 — Tag and release

Commit everything, make sure CI is green on `main`, then tag `v0.1.0`
(annotated) and push the tag. Watch the workflow, then download a binary for your
OS and verify its checksum.

- [ ] the GitHub release has 6 archives and `SHA256SUMS`
- [ ] `go install github.com/YOUR-USER/slug/cmd/slug@latest && slug --version` prints `v0.1.0`

<details class="solution">
<summary>Solution</summary>

```sh
git add -A && git commit -m "Release 0.1.0"
git push && gh run watch                    # CI green?
git tag -a v0.1.0 -m "v0.1.0"
git push origin v0.1.0
gh run watch                                # the Release workflow
gh release download v0.1.0 -p 'slug_*_linux_amd64.tar.gz' -p SHA256SUMS
sha256sum --check --ignore-missing SHA256SUMS
```

The tag also published `v0.1.0` on the module proxy, the moment anyone asked
for it. If the *workflow* fails, fix it and release `v0.1.1`. **Don't move
the tag**: the checksum database may already have recorded it.

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify go 11
```

</div>

## Going further

- GoReleaser can also publish a Homebrew tap, Scoop bucket, `.deb`/`.rpm`
  packages and container images.
- Sign checksums and add provenance with
  [artifact attestations](https://docs.github.com/en/actions/security-for-github-actions/using-artifact-attestations).

# Versions, changelogs and releases

## Semantic Versioning

A version number is a promise to your users. [SemVer](https://semver.org) defines
the promise for `MAJOR.MINOR.PATCH`:

| You changed… | Bump | Example |
|--------------|------|---------|
| Something that can break existing users (removed or renamed API, changed behaviour, raised requirements in an incompatible way) | **MAJOR** | 1.4.2 → 2.0.0 |
| Added functionality in a backwards-compatible way | **MINOR** | 1.4.2 → 1.5.0 |
| Fixed a bug, without changing the API | **PATCH** | 1.4.2 → 1.4.3 |

**Before 1.0**, everything is allowed to change. Most ecosystems (Cargo, npm)
then treat the *minor* number as the "major" one: `0.3.x` → `0.4.0` may break
things, `0.3.1` → `0.3.2` should not. Release 1.0 when you are ready to commit to
your API.

Pre-releases add a suffix: `1.0.0-alpha.1`, `1.0.0-rc.2`. They sort before the
final version and package managers don't pick them unless asked.

### What counts as "breaking"?

More than you might think: removing a public function, adding a required
parameter, changing a default, adding a variant to an exhaustive enum, changing
the output of a CLI people parse in scripts. When in doubt, it's breaking.
Each track lists the ecosystem-specific pitfalls.

Some ecosystems use a different scheme. Haskell's
[PVP](https://pvp.haskell.org) has *two* major components (`A.B.C.D`), and Go
puts the major version in the module path from v2 on. The tracks explain these.

## Changelogs

Commit logs are written for developers. A **changelog** is written for users:
what changed, in their terms, release by release. The
[Keep a Changelog](https://keepachangelog.com) format is a de facto standard:

```markdown
# Changelog

## [Unreleased]

### Fixed
- `--max 0` no longer panics.

## [0.2.0] - 2026-12-05

### Added
- `SLUG_SEP` environment variable.

[Unreleased]: https://github.com/you/slug/compare/v0.2.0...HEAD
[0.2.0]: https://github.com/you/slug/compare/v0.1.0...v0.2.0
```

- Newest first, one section per release, plus **Unreleased** at the top.
- Group entries under **Added**, **Changed**, **Deprecated**, **Removed**,
  **Fixed**, **Security**.
- Update `[Unreleased]` **in the same pull request** as the change, while you still
  remember why you made it. Releasing then means renaming the heading.

## Anatomy of a release

A release brings together several artifacts that must agree:

1. the **version** in your package manifest,
2. a **changelog** section with that version and the date,
3. an annotated **git tag** `vX.Y.Z` on the commit that contains both,
4. a **GitHub Release** for the tag: notes (from the changelog), prebuilt
   binaries, checksums,
5. the **package** in the registry (crates.io, PyPI, Hackage…), built from that
   same commit.

Do it in that order: bump and update the changelog in a pull request, merge, tag
the merge commit, push the tag, and let automation build everything from the tag.
**Never move or reuse a tag** once pushed. If a release is broken, publish a new
patch version.

## Release automation

Once the manual process makes sense to you, tools can do the bookkeeping:
[release-please](https://github.com/googleapis/release-please),
[release-plz](https://release-plz.dev) (Rust),
[GoReleaser](https://goreleaser.com) (Go),
[cargo-dist](https://opensource.axo.dev/cargo-dist/), semantic-release… Each
track does one release by hand first, because you can't debug automation you
don't understand.

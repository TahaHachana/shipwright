# Haskell track

In this track you build `slug` in Haskell and ship it: a library on
[Hackage](https://hackage.haskell.org) with its documentation, a CLI with
prebuilt binaries on GitHub Releases, CI across four GHC versions and three
operating systems, and a maintenance routine.

Haskell's ecosystem has its own customs, and this track teaches them rather
than copying another language's habits: version bounds on every dependency, the
[Package Versioning Policy](https://pvp.haskell.org) instead of SemVer, a
`tested-with` field that lists GHC versions, Haddock and doctests, and Hackage
revisions that fix a release's metadata without a new version.

## Before you start

You should be comfortable with basic Haskell: algebraic data types, type
classes, `Maybe` and `Either`, `do` notation, and modules. If not,
[Learn You a Haskell](https://learnyouahaskell.github.io) or the
[Haskell MOOC](https://haskell.mooc.fi) are enough.

You need git, a GitHub account, and either a container engine with the dev
container CLI (see [the background chapter](../common/devcontainers.md)) or
[GHCup](https://www.haskell.org/ghcup/) installed natively.

## The ecosystem at a glance

| Concern | Haskell tool |
|---------|--------------|
| Toolchain manager | [GHCup](https://www.haskell.org/ghcup/), pinned per project by `with-compiler` in `cabal.project` |
| Build tool & package manager | `cabal` (the alternative is [Stack](https://docs.haskellstack.org)) |
| Manifest / pin | `<package>.cabal` / `index-state` in `cabal.project` (or `cabal.project.freeze`) |
| Multi-package repositories | several packages in one `cabal.project` |
| Formatter / linter | [ormolu](https://github.com/tweag/ormolu) / [HLint](https://github.com/ndmitchell/hlint) |
| Tests | [hspec](https://hspec.github.io), [QuickCheck](https://hackage.haskell.org/package/QuickCheck), doctests with [doctest-parallel](https://hackage.haskell.org/package/doctest-parallel) |
| API docs | Haddock (`cabal haddock`), hosted on Hackage |
| Package registry | [Hackage](https://hackage.haskell.org), with package candidates to practise |
| Versioning | the [PVP](https://pvp.haskell.org): `A.B.C.D`, where `A.B` is the major version |

## Stages

| # | Stage | You will learn |
|---|-------|----------------|
| 1 | [Isolated dev environment](01-dev-environment.md) | dev containers, GHCup, pinning GHC in `cabal.project` |
| 2 | [Git repository & project layout](02-project-init.md) | `cabal init`, components, `cabal.project`, BSD-3-Clause |
| 3 | [The library](03-library.md) | export lists, smart constructors, `Either`, `Text`, Haddock |
| 4 | [Tests](04-unit-tests.md) | hspec, QuickCheck properties, test vectors, doctests |
| 5 | [Using libraries](05-dependencies.md) | Hackage, version bounds, `index-state`, freeze files, git and local packages |
| 6 | [The CLI & integration tests](06-cli.md) | optparse-applicative, exit codes, encodings, testing an executable |
| 7 | [Code quality](07-code-quality.md) | ormolu, HLint, GHC warnings, `tested-with`, git hooks |
| 8 | [Documentation & community files](08-docs.md) | Haddock coverage, README, CHANGELOG, CONTRIBUTING |
| 9 | [Continuous integration](09-ci.md) | `haskell-actions/setup`, a GHC matrix, caching the cabal store |
| 10 | [Packaging & publishing](10-publishing.md) | metadata, `cabal check`, `cabal sdist`, package candidates |
| 11 | [Releasing](11-release.md) | the PVP, tags, binaries, publishing on Hackage from CI |
| 12 | [Maintenance](12-maintenance.md) | `cabal outdated`, Hackage revisions, the issue → PR → release loop |

The reference solution for each stage is in
[`solutions/haskell/`](https://github.com/TahaHachana/shipwright/tree/main/solutions/haskell)
as a full project snapshot. Compare them with `diff -r` to see exactly what a stage
changes.

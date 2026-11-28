# Haskell track (coming soon)

This track is planned but not written yet. It will build the same
[`slug` project](../spec/slug.md) as every other track, through the same twelve
stages, the Haskell way.

| # | Stage | What it will cover in Haskell |
|---|-------|------------------------------|
| 1 | Isolated environment | dev container with [GHCup](https://www.haskell.org/ghcup/); pinning GHC with `cabal.project` |
| 2 | Repository & layout | `cabal init`, a library component plus an executable component, `cabal.project` |
| 3 | Library | module export lists, smart constructors for `Options`, `Either` for errors, `Text` |
| 4 | Unit tests | [hspec](https://hspec.github.io) or tasty, QuickCheck properties, doctest |
| 5 | Using libraries | Hackage, version bounds, `cabal.project.freeze`, Stackage snapshots |
| 6 | CLI & integration tests | [optparse-applicative](https://hackage.haskell.org/package/optparse-applicative), end-to-end tests |
| 7 | Code quality | [ormolu](https://github.com/tweag/ormolu)/fourmolu, [HLint](https://github.com/ndmitchell/hlint), `-Wall`, supported GHC versions |
| 8 | Docs & community | Haddock, the usual community files |
| 9 | CI | GitHub Actions with `haskell-actions/setup`, a matrix over GHC versions |
| 10 | Packaging | `cabal check`, `cabal sdist`, package candidates on Hackage |
| 11 | Release | the [PVP](https://pvp.haskell.org) (`A.B.C.D`), Hackage upload, docs upload, binaries |
| 12 | Maintenance | keeping bounds current, Hackage revisions, deprecating packages |

Until then, the [Rust track](../rust/index.md) shows the complete format, and the
[ecosystem cheat sheet](../appendix/ecosystem-matrix.md) compares the tools.

**Want to help write it?** See [Contributing a track](../appendix/contributing.md).

# Contributing to slug

Thanks for taking the time to contribute! Bug reports, documentation fixes and
code are all welcome.

## Reporting bugs and asking for features

Open an issue. For bugs, include the exact input, the command or code you ran,
what you expected and what you got, plus `slug --version`, your OS and your
GHC version.

## Development setup

The easiest way to get the right tools is the dev container:

```sh
devcontainer up --workspace-folder .
devcontainer exec --workspace-folder . bash
```

Otherwise install [GHCup](https://www.haskell.org/ghcup/), then the GHC version
named in `cabal.project` (`ghcup install ghc 9.10.3`), cabal, and the
formatter and linter at the versions CI uses:

```sh
cabal install ormolu-0.9.0.0
cabal install hlint-3.10
```

Then enable the git hooks once:

```sh
git config core.hooksPath .githooks
```

## Building and testing

```sh
cabal build all --enable-tests     # build first: the doctests need its environment file
cabal test all
cabal run slug -- "Hello, World!"
```

## Before you open a pull request

```sh
ormolu --mode inplace $(git ls-files '*.hs')
hlint .
cabal build all --enable-tests --ghc-options=-Werror
cabal test all
```

- Keep pull requests focused: one fix or feature per PR.
- Add tests: hspec specs in `test/`, command-line tests in `test-cli/`, and
  `>>>` examples in the Haddock comments.
- New dependencies need version bounds in `yourhandle-slug.cabal`, and must
  build with every GHC version in `tested-with`.
- Add a line under `## [Unreleased]` in `CHANGELOG.md` for user-visible changes.
- Write commit messages in the imperative mood: "Add --max option", not "Added…".

## Changing the slug rules

The expected behaviour is defined by the shared test vectors in
`test/data/vectors.json`. If you change a rule, change the vectors in the same
pull request and explain why.

## License

By contributing, you agree that your contributions will be licensed under the
BSD-3-Clause license.

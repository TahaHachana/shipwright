# slug

[![CI](https://github.com/your-user/slug/actions/workflows/ci.yml/badge.svg)](https://github.com/your-user/slug/actions/workflows/ci.yml)

Turn any text into a clean, URL-friendly slug.

```text
"Crème Brûlée: a recipe!"  ->  creme-brulee-a-recipe
```

`slug` is a Haskell library (`Text.Slug`) and a command-line tool. It
transliterates non-ASCII letters, splits the text into words of ASCII letters
and digits, and joins them with a separator, optionally keeping the letter case
and limiting the length at a word boundary.

## Install the command-line tool

With [GHCup](https://www.haskell.org/ghcup/) and cabal, from a clone of this
repository:

```sh
git clone https://github.com/your-user/slug
cd slug
cabal install exe:slug
```

## Use the command-line tool

```console
$ slug "Hello, World!"
hello-world
$ slug --sep _ --max 9 One Two Three
one_two
$ printf 'Crème Brûlée\nDon'"'"'t Panic\n' | slug
creme-brulee
don-t-panic
$ slug --sep x foo
option --sep: invalid separator 'x': it must be an ASCII punctuation character
```

`slug --help` lists every option. Invalid usage exits with code 2. The
`SLUG_SEP` and `SLUG_MAX` environment variables set defaults for `--sep` and
`--max`.

## Use the library

Add `yourhandle-slug ^>=0.1` to the `build-depends` of your component, and
fetch it from git in your `cabal.project`:

```text
source-repository-package
  type: git
  location: https://github.com/your-user/slug
  tag: v0.1.0.0
```

Then:

```haskell
{-# LANGUAGE OverloadedStrings #-}

import Data.Text.IO qualified as T
import Text.Slug

main :: IO ()
main = do
  T.putStrLn (slugify "Hello, World!") -- hello-world
  case mkSeparator '_' of
    Left err -> print err
    Right sep -> T.putStrLn (slugifyWith (setMaxLength 9 (setSeparator sep defaultOptions)) "One Two Three") -- one_two
```

For the API documentation, run `cabal haddock --open`.

## Supported GHC versions

slug is tested with GHC 9.6, 9.8, 9.10 and 9.12 (see `tested-with` in
`yourhandle-slug.cabal`).

## Contributing

Contributions are welcome! Read [CONTRIBUTING.md](CONTRIBUTING.md) to get
started, and please follow the [code of conduct](CODE_OF_CONDUCT.md).

## License

[BSD-3-Clause](LICENSE)

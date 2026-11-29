#!/usr/bin/env bash
# Installs the Haskell toolchain for this project. Run by postCreateCommand.
set -euo pipefail

CABAL_VERSION=3.16.1.0
ORMOLU_VERSION=0.9.0.0
HLINT_VERSION=3.10
# The GHC version is pinned in one place: the with-compiler line of cabal.project.
GHC_VERSION=$(sed -n 's/^with-compiler: *ghc-//p' cabal.project)

# Libraries GHC needs to link programs.
sudo apt-get update
sudo apt-get install -y --no-install-recommends \
    build-essential libffi-dev libgmp-dev libncurses-dev pkg-config zlib1g-dev

# GHCup alone (no default GHC), then exactly the versions this project uses.
curl --proto '=https' --tlsv1.2 -sSf https://get-ghcup.haskell.org |
    BOOTSTRAP_HASKELL_NONINTERACTIVE=1 BOOTSTRAP_HASKELL_MINIMAL=1 sh
export PATH="$HOME/.ghcup/bin:$PATH"
ghcup install ghc "$GHC_VERSION" --set
ghcup install cabal "$CABAL_VERSION" --set
ghcup install hls --set # the language server, for editors that use it

cabal update
"ghc-$GHC_VERSION" --version

# The formatter and linter, at the versions CI uses. They need different
# versions of ghc-lib-parser, so they are installed one at a time.
for tool in "ormolu-$ORMOLU_VERSION" "hlint-$HLINT_VERSION"; do
    cabal install --installdir "$HOME/.local/bin" --overwrite-policy=always "$tool"
done

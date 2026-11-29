#!/usr/bin/env bash
# Installs the Haskell toolchain for this project. Run by postCreateCommand.
set -euo pipefail

CABAL_VERSION=3.16.1.0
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

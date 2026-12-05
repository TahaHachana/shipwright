# Stage 1 — Development environment

section "Pinned compiler"
check_file cabal.project "create it — see task 1.2"
ghc_version="$(pinned_ghc)"
if [[ "$ghc_version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    pass "cabal.project pins GHC $ghc_version"
else
    fail "cabal.project doesn't pin an exact GHC version" "add a line like: with-compiler: ghc-9.10.3"
fi
if [[ -n "$ghc_version" ]]; then
    if [[ "$("ghc-$ghc_version" --numeric-version 2>/dev/null)" == "$ghc_version" ]]; then
        pass "ghc-$ghc_version is installed"
    else
        fail "ghc-$ghc_version is not installed" "ghcup install ghc $ghc_version"
    fi
fi
check_run "cabal works" "is cabal installed? run: ghcup install cabal --set" cabal --version

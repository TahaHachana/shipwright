# Stage 7 — Code quality

check_cabal_package
cabal="$(cabal_file)"

section "Configuration"
check_grep "$cabal" '^common ' "the .cabal file shares settings in a common stanza"
check_grep "$cabal" '-Wall' "GHC warnings are on (-Wall)"
check_grep "$cabal" '-Wcompat' "warnings about upcoming GHC changes are on (-Wcompat)"
if grep -Eq -- '-Werror' "$cabal"; then
    fail "the .cabal file turns warnings into errors" "remove -Werror: a new GHC would break your users' builds. Use --ghc-options=-Werror in CI"
else
    pass "no -Werror in the .cabal file"
fi
tested="$(cabal_field tested-with)"
if [[ "$(grep -oE '[0-9]+\.[0-9]+(\.[0-9]+)?' <<<"$tested" | wc -l)" -ge 2 ]]; then
    pass "tested-with lists the supported GHC versions ($tested)"
else
    fail "tested-with doesn't list several GHC versions" "tested-with: GHC ==9.6.7 || ==9.8.4 || ==9.10.3 || ==9.12.2"
fi
if [[ -n "$(pinned_ghc)" ]] && grep -qF "$(pinned_ghc)" <<<"$tested"; then
    pass "the pinned GHC $(pinned_ghc) is one of them"
else
    fail "the GHC pinned in cabal.project is not in tested-with"
fi
check_file .hlint.yaml "hlint --default > .hlint.yaml, then trim it (task 7.2)"

section "Checks"
mapfile -t sources < <(haskell_sources)
if command -v ormolu >/dev/null; then
    check_run "ormolu --mode check" "run: ormolu --mode inplace \$(git ls-files '*.hs')" ormolu --mode check "${sources[@]}"
else
    fail "ormolu is not installed" "cabal install ormolu (task 7.1)"
fi
if command -v hlint >/dev/null; then
    check_run "hlint finds nothing" "fix the hints above, or ignore them in .hlint.yaml" hlint "${sources[@]}"
else
    fail "hlint is not installed" "cabal install hlint (task 7.2)"
fi
check_run "cabal build all with -Werror" "fix the warnings above" \
    cabal build all --enable-tests --ghc-options=-Werror

section "Git hook"
if [[ -x .githooks/pre-commit ]]; then pass ".githooks/pre-commit is executable"
else fail ".githooks/pre-commit is missing or not executable" "chmod +x .githooks/pre-commit"; fi
if in_ci; then skip "core.hooksPath"
elif [[ "$(git config core.hooksPath)" == .githooks ]]; then pass "git uses .githooks"
else fail "git is not using .githooks" "git config core.hooksPath .githooks"; fi
warn_uncommitted

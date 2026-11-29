# Stage 9 — Continuous integration

check_cabal_package
ci=.github/workflows/ci.yml

section "Workflow"
check_file "$ci" "create it — see task 9.1"
check_grep "$ci" 'pull_request' "runs on pull requests"
check_grep "$ci" 'haskell-actions/setup' "installs GHC with haskell-actions/setup"
check_grep "$ci" 'cabal test' "runs the tests"
check_grep "$ci" 'Werror' "turns warnings into errors"
check_grep "$ci" 'ormolu' "checks formatting"
check_grep "$ci" 'hlint' "runs hlint"
check_grep "$ci" 'windows-latest' "tests on Windows"
check_grep "$ci" 'macos-latest' "tests on macOS"
for ghc in $(cabal_field tested-with | grep -oE '[0-9]+\.[0-9]+(\.[0-9]+)?'); do
    if grep -qF "$ghc" "$ci" 2>/dev/null; then pass "tests GHC $ghc from tested-with"
    else fail "GHC $ghc is in tested-with, but not in the CI matrix" "add \"$ghc\" to the ghc list"; fi
done
if command -v actionlint >/dev/null; then
    check_run "actionlint is happy" "fix the problems above" actionlint "$ci"
else
    skip "actionlint (not installed)"
fi
check_grep README.md 'badge\.svg' "README shows a CI badge"
in_ci || warn "verify cannot see GitHub: open the Actions tab and make sure the run is green"
warn_uncommitted

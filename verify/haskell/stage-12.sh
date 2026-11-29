# Stage 12 — Maintenance

check_cabal_package
version="$(package_version)"

section "Automation & templates"
check_file .github/dependabot.yml
check_grep .github/dependabot.yml 'package-ecosystem: *"?github-actions' "Dependabot watches GitHub Actions"
if grep -lE 'cabal outdated' .github/workflows/*.yml 2>/dev/null | xargs -r grep -l 'schedule:' | grep -q .; then
    pass "a scheduled workflow runs cabal outdated"
else
    fail "no scheduled workflow runs cabal outdated" "Dependabot doesn't support cabal: see task 12.1"
fi
if compgen -G ".github/ISSUE_TEMPLATE/*.y*ml" >/dev/null || compgen -G ".github/ISSUE_TEMPLATE/*.md" >/dev/null; then
    pass "issue templates exist"
else
    fail "no issue templates" "add .github/ISSUE_TEMPLATE/bug_report.yml (task 12.2)"
fi
check_file .github/pull_request_template.md

section "The SLUG_SEP / SLUG_MAX feature"
build_cli
if [[ -x "$SLUG_BIN" ]]; then
    check_output "SLUG_SEP=_ SLUG_MAX=9 slug 'one two three'" "one_two" \
        env SLUG_SEP=_ SLUG_MAX=9 "$SLUG_BIN" "one two three"
    check_output "flags override the environment" "one.two" env SLUG_SEP=_ "$SLUG_BIN" --sep . "one two"
    env SLUG_SEP=x "$SLUG_BIN" "one two" >/dev/null 2>&1; code=$?
    if [[ $code -eq 2 ]]; then pass "an invalid SLUG_SEP exits with code 2"
    else fail "an invalid SLUG_SEP exited with $code, expected 2" "validate it like --sep"; fi
fi
build_and_test

section "Release $version"
if [[ "$version" == 0.1.0.0 ]]; then
    fail "version is still $version" "a new feature is a minor change under the PVP: 0.1.1.0"
else
    pass "version bumped to $version"
fi
check_grep CHANGELOG.md "^## \\[${version//./\\.}\\] - " "CHANGELOG.md has a section for $version"
if in_ci; then
    skip "git tag checks"
elif [[ "$(git cat-file -t "v$version" 2>/dev/null)" == tag ]]; then
    pass "annotated tag v$version exists"
else
    fail "no annotated tag v$version" "git tag -a v$version -m \"v$version\" && git push origin v$version"
fi
warn_uncommitted

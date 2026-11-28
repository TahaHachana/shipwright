# Stage 12 — Maintenance

check_cmake_project
version="$(project_version)"

section "Automation & templates"
check_file .github/dependabot.yml
check_grep .github/dependabot.yml 'package-ecosystem: *"?vcpkg' "Dependabot updates the vcpkg baseline"
check_grep .github/dependabot.yml 'package-ecosystem: *"?github-actions' "Dependabot watches GitHub Actions"
check_grep CONTRIBUTING.md 'SHA512' "CONTRIBUTING explains how to update the overlay port"
if compgen -G ".github/ISSUE_TEMPLATE/*.y*ml" >/dev/null || compgen -G ".github/ISSUE_TEMPLATE/*.md" >/dev/null; then
    pass "issue templates exist"
else
    fail "no issue templates" "add .github/ISSUE_TEMPLATE/bug_report.yml (task 12.2)"
fi
check_file .github/pull_request_template.md

section "The SLUG_SEP / SLUG_MAX feature"
configure_and_build
SLUG_BIN="$(slug_binary)"
if [[ -n "$SLUG_BIN" ]]; then
    check_output "SLUG_SEP=_ SLUG_MAX=9 slug 'one two three'" "one_two" \
        env SLUG_SEP=_ SLUG_MAX=9 "$SLUG_BIN" "one two three"
    check_output "options override the environment" "one.two" env SLUG_SEP=_ "$SLUG_BIN" --sep . "one two"
    env SLUG_SEP=x "$SLUG_BIN" text >/dev/null 2>&1; code=$?
    if [[ $code -eq 2 ]]; then pass "an invalid SLUG_SEP exits with code 2"
    else fail "an invalid SLUG_SEP exited with $code"; fi
fi
check_grep docs/slug.1 'SLUG_SEP' "the man page documents the variables"
check_run "ctest passes" "fix the failing tests above" ctest --test-dir "$BUILD" --output-on-failure

section "Release $version"
if [[ "$version" == 0.1.* || "$version" == 0.0.* ]]; then
    fail "version is still $version" "a new feature in 0.x means a minor bump: 0.2.0"
else
    pass "version bumped to $version"
fi
check_grep CHANGELOG.md "^## \\[${version//./\\.}\\] - " "CHANGELOG.md has a section for $version"
check_annotated_tag "v$version"
warn_uncommitted

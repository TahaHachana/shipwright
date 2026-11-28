# Stage 12 — Maintenance

check_go_module
version="$(changelog_version)"

section "Automation & templates"
check_file .github/dependabot.yml
check_grep .github/dependabot.yml 'package-ecosystem: *"?gomod' "Dependabot watches Go modules"
check_grep .github/dependabot.yml 'package-ecosystem: *"?github-actions' "Dependabot watches GitHub Actions"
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
fi
check_run "go test ./..." "fix the failing tests above" go test ./...

section "Release ${version:-?}"
if [[ -z "$version" || "$version" == 0.1.* || "$version" == 0.0.* ]]; then
    fail "the newest release in CHANGELOG.md is ${version:-missing}" "a new feature in 0.x means a minor bump: 0.2.0"
else
    pass "a new minor release is in the changelog ($version)"
    check_annotated_tag "v$version"
fi
warn_uncommitted

# Stage 12 — Maintenance

check_python_project
version="$(uv version --short 2>/dev/null)"

section "Automation & templates"
check_file .github/dependabot.yml
check_grep .github/dependabot.yml 'package-ecosystem: *"?uv' "Dependabot watches uv dependencies"
check_grep .github/dependabot.yml 'package-ecosystem: *"?github-actions' "Dependabot watches GitHub Actions"
if compgen -G ".github/ISSUE_TEMPLATE/*.y*ml" >/dev/null || compgen -G ".github/ISSUE_TEMPLATE/*.md" >/dev/null; then
    pass "issue templates exist"
else
    fail "no issue templates" "add .github/ISSUE_TEMPLATE/bug_report.yml (task 12.2)"
fi
check_file .github/pull_request_template.md

section "The SLUG_SEP / SLUG_MAX feature"
check_output "SLUG_SEP=_ SLUG_MAX=9 slug 'one two three'" "one_two" \
    env SLUG_SEP=_ SLUG_MAX=9 uv run --quiet slug "one two three"
check_output "options override the environment" "one.two" env SLUG_SEP=_ uv run --quiet slug --sep . "one two"
check_run "uv run pytest" "fix the failing tests above" uv run --quiet pytest -q

section "Release $version"
if [[ "$version" == 0.1.* || "$version" == 0.0.* ]]; then
    fail "version is still $version" "a new feature in 0.x means a minor bump: uv version --bump minor"
else
    pass "version bumped to $version"
fi
check_grep CHANGELOG.md "^## \\[${version//./\\.}\\] - " "CHANGELOG.md has a section for $version"
check_annotated_tag "v$version"
warn_uncommitted

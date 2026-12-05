# Stage 11 — Releasing

check_python_project
version="$(uv version --short 2>/dev/null)"

section "Version $version"
check_grep CHANGELOG.md "^## \\[${version//./\\.}\\] - [0-9]{4}-[0-9]{2}-[0-9]{2}" \
    "CHANGELOG.md has a dated section for $version" "## [$version] - YYYY-MM-DD"
check_grep CHANGELOG.md "^\\[${version//./\\.}\\]: " "the $version heading links to the release"

section "Release workflow"
release=.github/workflows/release.yml
check_file "$release" "create it — see task 11.3"
check_grep "$release" 'tags:' "triggered by pushing a tag"
check_grep "$release" 'uv version' "checks that the tag matches pyproject.toml"
check_grep "$release" 'id-token: write' "publishes with trusted publishing (no API token)"
check_grep "$release" 'environment:' "publishes from a protected environment"
check_grep "$release" 'test\.pypi\.org' "publishes to TestPyPI" "repository-url: https://test.pypi.org/legacy/"
check_grep "$release" 'contents: write' "can create the GitHub release"

section "Tag v$version"
check_annotated_tag "v$version"
if ! in_ci; then
    if command -v gh >/dev/null; then
        check_run "GitHub release v$version exists" "watch the Release workflow in the Actions tab" gh release view "v$version"
    fi
    name="$(project_field name)"
    if curl -fsS "https://test.pypi.org/pypi/$name/$version/json" >/dev/null 2>&1; then pass "$name $version is on TestPyPI"
    else fail "$name $version is not on TestPyPI" "watch the Release workflow, and check the trusted publisher (task 11.2)"; fi
fi
warn_uncommitted

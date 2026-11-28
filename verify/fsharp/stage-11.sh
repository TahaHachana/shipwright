# Stage 11 — Releasing

check_dotnet_solution
version="$(msbuild_property "$LIB_PROJECT" Version)"

section "Version $version"
check_grep CHANGELOG.md "^## \\[${version//./\\.}\\] - [0-9]{4}-[0-9]{2}-[0-9]{2}" \
    "CHANGELOG.md has a dated section for $version" "## [$version] - YYYY-MM-DD"
check_grep CHANGELOG.md "^\\[${version//./\\.}\\]: " "the $version heading links to the release"

section "Release workflow"
release=.github/workflows/release.yml
check_file "$release" "create it — see task 11.3"
check_grep "$release" 'tags:' "triggered by pushing a tag"
check_grep "$release" 'getProperty:Version' "checks that the tag matches the project version"
check_grep "$release" 'id-token: write' "publishes with trusted publishing (no long-lived API key)"
check_grep "$release" 'NuGet/login' "exchanges the OIDC token for a NuGet key"
check_grep "$release" 'PublishSingleFile' "builds self-contained binaries"
check_grep "$release" 'contents: write' "can create the GitHub release"

section "Tag v$version"
check_annotated_tag "v$version"
if ! in_ci && command -v gh >/dev/null; then
    check_run "GitHub release v$version exists" "watch the Release workflow in the Actions tab" gh release view "v$version"
fi
warn_uncommitted

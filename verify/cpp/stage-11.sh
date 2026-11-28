# Stage 11 — Releasing

check_cmake_project
version="$(project_version)"

section "Version $version"
check_grep CHANGELOG.md "^## \\[${version//./\\.}\\] - [0-9]{4}-[0-9]{2}-[0-9]{2}" \
    "CHANGELOG.md has a dated section for $version" "## [$version] - YYYY-MM-DD"
check_grep CHANGELOG.md "^\\[${version//./\\.}\\]: " "the $version heading links to the release"
check_grep docs/slug.1 "slug ${version//./\\.}" "the man page shows version $version"
port_version="$(sed -n 's/.*"version" *: *"\([^"]*\)".*/\1/p' ports/slug/vcpkg.json | head -n 1)"
if [[ "$port_version" == "$version" ]]; then pass "ports/slug has version $version"; else fail "ports/slug has version ${port_version:-?}, not $version"; fi

section "Release workflow"
release=.github/workflows/release.yml
check_file "$release" "create it — see task 11.2"
check_grep "$release" 'tags:' "triggered by pushing a tag"
check_grep "$release" 'git archive' "publishes a source tarball"
check_grep "$release" '--component cli' "publishes the CLI (the cli install component)"
check_grep "$release" 'windows' "builds for Windows"
check_grep "$release" 'sha256sum|shasum' "publishes checksums"
check_grep "$release" 'contents: write' "can create the GitHub release"

section "Tag v$version"
check_annotated_tag "v$version"
if ! in_ci && command -v gh >/dev/null; then
    check_run "GitHub release v$version exists" "watch the Release workflow in the Actions tab" gh release view "v$version"
fi
warn_uncommitted

# Stage 11 — Releasing

check_go_module
version="$(changelog_version)"

section "Changelog"
if [[ -n "$version" ]]; then pass "CHANGELOG.md has a dated release section ($version)"
else fail "CHANGELOG.md has no dated release section" "## [0.1.0] - YYYY-MM-DD"; fi
[[ -n "$version" ]] && check_grep CHANGELOG.md "^\\[${version//./\\.}\\]: " "the $version heading links to the release"

section "GoReleaser"
check_file .goreleaser.yaml "goreleaser init, then edit it (task 11.2)"
check_grep .goreleaser.yaml 'windows' "builds for Windows"
check_grep .goreleaser.yaml 'darwin' "builds for macOS"
check_grep .goreleaser.yaml 'main\.version' "stamps the version into the binary"
if command -v goreleaser >/dev/null; then
    check_run "goreleaser check" "fix the configuration problems above" goreleaser check
else
    skip "goreleaser check (not installed)"
fi

section "Release workflow"
release=.github/workflows/release.yml
check_file "$release" "create it — see task 11.3"
check_grep "$release" 'tags:' "triggered by pushing a tag"
check_grep "$release" 'contents: write' "has permission to create releases"
check_grep "$release" 'goreleaser' "runs GoReleaser"
check_grep "$release" 'fetch-depth: 0' "checks out the full history (GoReleaser needs the tags)"

section "Tag v$version"
if [[ -n "$version" ]]; then
    check_annotated_tag "v$version"
    if ! in_ci && command -v gh >/dev/null; then
        check_run "GitHub release v$version exists" "watch the Release workflow in the Actions tab" gh release view "v$version"
    fi
fi
warn_uncommitted

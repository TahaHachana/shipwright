# Stage 11 — Releasing

check_cabal_package
version="$(package_version)"

section "Version $version"
if [[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]]; then pass "the version has the PVP's four components"
else warn "version $version doesn't have four components" "the PVP's A.B.C.D, e.g. 0.1.0.0"; fi
check_changelog_version "$version"

section "Release workflow"
release=.github/workflows/release.yml
check_file "$release" "create it — see task 11.3"
check_grep "$release" 'tags:' "triggered by pushing a tag"
check_grep "$release" 'contents: write' "has permission to create releases"
check_grep "$release" 'windows' "builds a Windows binary"
check_grep "$release" 'macos' "builds a macOS binary"
check_grep "$release" 'sha256sum|shasum' "publishes checksums"
check_grep "$release" 'cabal upload' "uploads the package to Hackage"
if command -v actionlint >/dev/null; then
    check_run "actionlint is happy" "fix the problems above" actionlint "$release"
else
    skip "actionlint (not installed)"
fi

section "Tag v$version"
check_release_tag "$version"
warn_uncommitted

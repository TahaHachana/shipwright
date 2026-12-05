# Stage 11 — Releasing

check_cargo_project
version="$(workspace_version)"

section "Version $version"
check_grep CHANGELOG.md "^## \\[${version//./\\.}\\] - [0-9]{4}-[0-9]{2}-[0-9]{2}" \
    "CHANGELOG.md has a dated section for $version" "## [$version] - YYYY-MM-DD"
check_grep CHANGELOG.md "^\\[${version//./\\.}\\]: " "the $version heading links to the release"

section "Release workflow"
release=.github/workflows/release.yml
check_file "$release" "create it — see task 11.3"
check_grep "$release" 'tags:' "triggered by pushing a tag"
check_grep "$release" 'contents: write' "has permission to create releases"
check_grep "$release" 'windows' "builds a Windows binary"
check_grep "$release" 'apple-darwin|macos' "builds a macOS binary"
check_grep "$release" 'sha256sum|shasum' "publishes checksums"
if grep -q 'cargo publish' "$release" 2>/dev/null; then
    check_grep "$release" 'id-token: write' "publishes to crates.io with trusted publishing (no API token)"
else
    warn "the workflow doesn't publish to crates.io" "optional: see task 11.5"
fi

section "Tag v$version"
if in_ci; then
    skip "git tag checks"
elif ! git rev-parse -q --verify "refs/tags/v$version" >/dev/null; then
    fail "tag v$version does not exist" "git tag -a v$version -m \"v$version\" && git push origin v$version"
else
    if [[ "$(git cat-file -t "v$version")" == tag ]]; then pass "v$version is an annotated tag"
    else fail "v$version is a lightweight tag" "recreate it with git tag -a (task 11.4)"; fi
    if git show "v$version:Cargo.toml" 2>/dev/null | grep -qx "version = \"$version\""; then
        pass "the tagged commit has version $version in Cargo.toml"
    else
        fail "the tagged commit's Cargo.toml is not version $version" "bump, commit, then tag"
    fi
    if git ls-remote --exit-code --tags origin "v$version" >/dev/null 2>&1; then pass "v$version is pushed to origin"
    else fail "v$version is not on origin" "git push origin v$version"; fi
    if command -v gh >/dev/null; then
        check_run "GitHub release v$version exists" "watch the Release workflow in the Actions tab" gh release view "v$version"
    else
        skip "GitHub release (gh not installed)"
    fi
fi
warn_uncommitted

# Stage 8 — Documentation & community files

check_cabal_package

section "Files"
check_grep CHANGELOG.md '^## \[Unreleased\]' "CHANGELOG.md has an [Unreleased] section" "follow keepachangelog.com"
check_file CONTRIBUTING.md
check_file CODE_OF_CONDUCT.md
check_file SECURITY.md
check_grep README.md '^```(console|sh|shell|bash)' "README shows how to use the CLI"
check_grep README.md '^```haskell' "README shows how to use the library"
check_grep README.md '^## License' "README has a License section"
if cabal_stanza '^extra-doc-files:' | grep -q 'CHANGELOG.md' || grep -Eq '^extra-doc-files:.*CHANGELOG\.md' "$(cabal_file)"; then
    pass "CHANGELOG.md is in extra-doc-files (Hackage shows it)"
else
    fail "CHANGELOG.md is not in extra-doc-files" "list it there, so Hackage shows it"
fi

section "API docs"
check_haddock "lib:$(package_name)"
build_and_test
warn_uncommitted

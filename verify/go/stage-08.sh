# Stage 8 — Documentation & community files

check_go_module

section "Files"
check_grep CHANGELOG.md '^## \[Unreleased\]' "CHANGELOG.md has an [Unreleased] section" "follow keepachangelog.com"
check_file CONTRIBUTING.md
check_file CODE_OF_CONDUCT.md
check_file SECURITY.md
check_grep README.md '^```(console|sh|shell|bash)' "README shows how to use the CLI"
check_grep README.md '^```go' "README shows how to use the package"
check_grep README.md 'go install ' "README shows how to install the CLI"
check_grep README.md '^## License' "README has a License section"

section "API docs"
check_run "go doc renders the package" "fix the doc comments" go doc -all .
if go doc -all . 2>/dev/null | grep -qE '^func New\(' && go doc New 2>/dev/null | sed -n '2,$p' | grep -q '[a-z]'; then
    pass "New has a doc comment"
else
    fail "New has no doc comment" "every exported name needs one; start it with the name"
fi
check_run "examples pass" "fix the // Output: comments" go test -run '^Example' .
warn_uncommitted

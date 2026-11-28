# Stage 8 — Documentation & community files

check_cmake_project

section "Files"
check_grep CHANGELOG.md '^## \[Unreleased\]' "CHANGELOG.md has an [Unreleased] section" "follow keepachangelog.com"
check_file CONTRIBUTING.md
check_file CODE_OF_CONDUCT.md
check_file SECURITY.md
check_grep README.md '^```(console|sh|shell|bash)' "README shows how to build and use the CLI"
check_grep README.md '^```cpp$' "README shows how to use the library"
check_grep CONTRIBUTING.md 'vcpkg' "CONTRIBUTING explains the vcpkg workflow"
check_grep README.md '^## License' "README has a License section"

section "Manual page"
check_file docs/slug.1 "write a man page (task 8.3)"
if command -v groff >/dev/null; then
    check_run "the man page renders without warnings" "fix the roff markup" groff -man -Tutf8 -ww -z docs/slug.1
else
    skip "man page rendering (groff not installed)"
fi
check_grep include/slug/slug.hpp '@throws|\\throws' "the header documents what throws (Doxygen)"
warn_uncommitted

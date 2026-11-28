# Stage 2 — Git repository & project layout

check_cmake_project

section "Repository"
check_git_repo
if ! in_ci; then
    if git rev-parse --verify -q HEAD >/dev/null; then pass "at least one commit"
    else fail "no commits yet" "git add -A && git commit -m \"Initial commit\""; fi
    branch="$(git symbolic-ref --short -q HEAD)"
    if [[ "$branch" == main ]]; then pass "default branch is main"
    else warn "current branch is '$branch', not main" "git branch -m main"; fi
    if url="$(git remote get-url origin 2>/dev/null)"; then pass "remote 'origin' is set ($url)"
    else fail "no 'origin' remote" "gh repo create slug --public --source . --push"; fi
    if [[ -z "$(git ls-files build)" ]]; then pass "build/ is not committed"
    else fail "build/ is committed" "git rm -r --cached build && git commit"; fi
fi
check_grep .gitignore '^/?build/?$' ".gitignore ignores build/"

section "Community basics"
check_file README.md
check_file LICENSE "add the full license text (task 2.2)"
check_file .editorconfig

section "Project layout"
check_grep CMakeLists.txt '^cmake_minimum_required\(VERSION 3\.' "cmake_minimum_required is declared"
check_grep CMakeLists.txt 'VERSION [0-9]+\.[0-9]+\.[0-9]+' "project() has a VERSION"
check_file include/slug/slug.hpp "public headers go in include/slug/ (task 2.3)"
configure_and_build
SLUG_BIN="$(slug_binary)"
if [[ -n "$SLUG_BIN" ]]; then pass "the build produces a program named slug"
else fail "no program named slug was built" 'set_target_properties(slug-cli PROPERTIES OUTPUT_NAME slug)'; fi
warn_uncommitted

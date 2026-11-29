# Stage 2 — Git repository & project layout

section "Repository"
check_git_repo
if ! in_ci; then
    if git rev-parse --verify -q HEAD >/dev/null; then
        pass "at least one commit"
    else
        fail "no commits yet" "git add -A && git commit -m \"Initial commit\""
    fi
    branch="$(git symbolic-ref --short -q HEAD)"
    if [[ "$branch" == main ]]; then pass "default branch is main"
    else warn "current branch is '$branch', not main" "git branch -m main"; fi
    if git remote get-url origin >/dev/null 2>&1; then pass "remote 'origin' is set ($(git remote get-url origin))"
    else fail "no 'origin' remote" "create the GitHub repo, then: git remote add origin <url> && git push -u origin main"; fi
    if [[ -z "$(git ls-files dist-newstyle)" ]]; then pass "build output (dist-newstyle/) is not committed"
    else fail "dist-newstyle/ is committed" "git rm -r --cached dist-newstyle && git commit"; fi
fi
check_grep .gitignore '^/?dist-newstyle/?$' ".gitignore ignores dist-newstyle/"

section "Community basics"
check_file README.md "every project needs one — see task 2.4"
check_file LICENSE "add the license text (task 2.3)"
check_file .editorconfig

section "Cabal package"
check_cabal_package
check_grep "$(cabal_file)" '^license:[[:space:]]*[A-Za-z]' "the .cabal file declares a license" "license: BSD-3-Clause"
check_grep cabal.project '^packages:' "cabal.project lists the project's packages" "packages: ."
if [[ -n "$(cabal_stanza '^library$')" ]]; then pass "the package has a library"
else fail "the package has no library component" "cabal init --libandexe creates one"; fi
if [[ -n "$(cabal_stanza '^executable +slug$')" ]]; then pass "the package has an executable named slug"
else fail "no executable named slug" "rename the executable stanza: executable slug"; fi
check_run "cabal build all" "fix the build errors above" cabal build all
warn_uncommitted

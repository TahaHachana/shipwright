# Stage 2 — Git repository & project layout

check_go_module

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
fi
check_file .gitignore

section "Community basics"
check_file README.md
if compgen -G "LICENSE*" >/dev/null; then pass "license file present"
else fail "no LICENSE file" "add the full license text as LICENSE (task 2.2)"; fi
check_file .editorconfig

section "Module layout"
mod="$(module_path)"
if [[ "$mod" == */*/* ]]; then pass "module path looks like a repository path ($mod)"
else fail "module path '$mod' is not a repository path" "use github.com/YOUR-USER/slug so others can go get it"; fi
if grep -lqs '^package slug$' ./*.go; then pass "package slug lives at the module root"
else fail "no package slug at the module root" "add doc.go with: package slug"; fi
check_file cmd/slug/main.go "the command lives in cmd/slug (task 2.4)"
check_run "go build ./..." "fix the build errors above" go build ./...
check_run "go vet ./..." "fix the problems above" go vet ./...
warn_uncommitted

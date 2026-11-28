# Stage 2 — Git repository & project layout

check_dotnet_solution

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
    if [[ -z "$(git ls-files '*/bin/*' '*/obj/*')" ]]; then pass "build output (bin/, obj/) is not committed"
    else fail "bin/ or obj/ is committed" "git rm -r --cached '**/bin' '**/obj' && git commit"; fi
fi
check_grep .gitignore '^/?bin/?$' ".gitignore ignores bin/"
check_grep .gitignore '^/?obj/?$' ".gitignore ignores obj/"

section "Community basics"
check_file README.md
check_file LICENSE "add the full license text (task 2.2)"
check_file .editorconfig

section "Solution layout"
check_file "$LIB_PROJECT" "dotnet new classlib -lang F# -n Slug -o src/Slug"
check_file "$CLI_PROJECT" "dotnet new console -lang F# -n Slug.Cli -o src/Slug.Cli"
projects="$(dotnet sln list 2>/dev/null)"
if grep -q 'Slug.fsproj' <<<"$projects" && grep -q 'Slug.Cli.fsproj' <<<"$projects"; then
    pass "both projects are in the solution"
else
    fail "the solution doesn't list both projects" "dotnet sln add src/Slug/Slug.fsproj src/Slug.Cli/Slug.Cli.fsproj"
fi
check_grep Directory.Build.props '<TargetFramework>' "Directory.Build.props sets shared properties" "move TargetFramework there (task 2.4)"
check_run "dotnet build" "fix the build errors above" dotnet build --nologo --verbosity quiet
warn_uncommitted

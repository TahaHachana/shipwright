# Stage 2 — Git repository & project layout

check_python_project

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
    if [[ -z "$(git ls-files .venv)" ]]; then pass ".venv is not committed"
    else fail ".venv is committed" "git rm -r --cached .venv && git commit"; fi
fi
check_grep .gitignore '^/?\.venv/?$' ".gitignore ignores .venv"

section "Community basics"
check_file README.md
check_file LICENSE "add the full license text (task 2.2)"
check_file .editorconfig

section "Project metadata"
check_grep pyproject.toml '^requires-python *= *"' "pyproject.toml declares requires-python"
check_grep pyproject.toml '^license *= *"[^"]+"' "an SPDX license expression" 'license = "MIT"'
check_grep pyproject.toml '^\[build-system\]' "a [build-system] table"
check_file src/slug/__init__.py "use the src/ layout: src/slug/__init__.py (task 2.3)"
check_file uv.lock "run: uv lock"
check_tracked uv.lock "commit uv.lock: it makes every environment identical"
check_run "uv sync --locked" "uv.lock is out of date with pyproject.toml; run: uv lock" uv sync --quiet --locked
check_run "import slug works" "is the package in src/slug?" uv run --quiet python -c "import slug"
warn_uncommitted

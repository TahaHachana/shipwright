# Stage 8 — Documentation & community files

check_python_project

section "Files"
check_grep CHANGELOG.md '^## \[Unreleased\]' "CHANGELOG.md has an [Unreleased] section" "follow keepachangelog.com"
check_file CONTRIBUTING.md
check_file CODE_OF_CONDUCT.md
check_file SECURITY.md
check_grep README.md '^```(console|sh|shell|bash)' "README shows how to use the CLI"
check_grep README.md '^```python' "README shows how to use the library"
check_grep README.md '(uv tool install|pipx install)' "README shows how to install the CLI"
check_grep README.md '^## License' "README has a License section"
check_grep CONTRIBUTING.md 'uv (sync|run)' "CONTRIBUTING explains the uv workflow"

section "API docs"
check_run "pydoc renders slug.slugify" "fix the docstrings" uv run --quiet python -m pydoc slug.slugify
check_run "docstrings follow the configured convention (ruff D rules)" "add D to [tool.ruff.lint] select and fix what it finds" \
    uv run --quiet ruff check --select D src
warn_uncommitted

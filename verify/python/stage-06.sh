# Stage 6 — The CLI and integration tests

check_python_project

section "Entry points"
if toml_table pyproject.toml project.scripts | grep -Eq '^"?slug"? *= *"'; then pass "[project.scripts] installs a slug command"
else fail "no slug entry in [project.scripts]" 'slug = "slug.cli:main"'; fi
check_file src/slug/__main__.py "lets users run python -m slug"
check_run "uv sync" "fix the errors above" uv sync --quiet

section "Behaviour"
check_output "slug 'Hello, World!'" "hello-world" run_slug "Hello, World!"
check_output "several arguments are joined" "hello-big-world" run_slug Hello big World
check_output "reads lines from stdin" $'first-post\nsecond-post' \
    bash -c 'printf "First post\nSecond post\n" | env -u SLUG_SEP -u SLUG_MAX uv run --quiet slug'
check_output "--sep _ --max 9 --keep-case" "One_Two" run_slug --sep _ --max 9 --keep-case "One Two Three"
check_output "-s . -m 7 (short options)" "one.two" run_slug -s . -m 7 "one two three"
run_slug --sep x text >/dev/null 2>&1; code=$?
if [[ $code -eq 2 ]]; then pass "invalid --sep exits with code 2"
else fail "invalid --sep exited with $code, expected 2" "use an argparse type= function that raises ArgumentTypeError"; fi
if run_slug --version 2>/dev/null | grep -qE '^slug [0-9]'; then pass "--version prints the version"
else fail "--version does not print 'slug <version>'" "importlib.metadata.version()"; fi
check_output "python -m slug works" "a-b" env -u SLUG_SEP -u SLUG_MAX uv run --quiet python -m slug "a b"

section "Tests"
if grep -lqs 'slug.cli\|from slug import cli\|"-m", "slug"' tests/*.py; then pass "the CLI has tests"
else fail "no tests for the CLI" "create tests/test_cli.py (task 6.4)"; fi
check_run "uv run pytest" "fix the failing tests above" uv run --quiet pytest -q
warn_uncommitted

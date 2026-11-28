# Stage 7 — Code quality

check_python_project

section "Configuration"
check_grep pyproject.toml '^\[tool\.ruff' "ruff is configured in pyproject.toml"
check_grep pyproject.toml '^\[tool\.mypy\]' "mypy is configured in pyproject.toml"
if toml_table pyproject.toml tool.mypy | grep -Eq '^strict *= *true'; then pass "mypy runs in strict mode"
else fail "mypy is not strict" "add strict = true under [tool.mypy]"; fi
group="$(toml_table pyproject.toml dependency-groups)"
if grep -q '"ruff' <<<"$group" && grep -q '"mypy' <<<"$group"; then pass "ruff and mypy are pinned development dependencies"
else fail "ruff and mypy are not both in the dev group" "uv add --dev ruff mypy"; fi

section "Checks"
check_run "ruff format --check" "run: uv run ruff format ." uv run --quiet ruff format --check .
check_run "ruff check" "fix the problems above (uv run ruff check --fix fixes many)" uv run --quiet ruff check .
check_run "mypy src tests" "fix the type errors above" uv run --quiet mypy src tests

section "Oldest supported Python"
oldest="$(sed -n 's/^requires-python *= *">=\([0-9.]*\)".*/\1/p' pyproject.toml)"
if [[ -z "$oldest" ]]; then
    fail "cannot read the minimum version from requires-python" 'requires-python = ">=3.11"'
else
    check_run "tests pass on Python $oldest" "uv run --isolated --python $oldest pytest" \
        uv run --quiet --isolated --python "$oldest" pytest -q -p no:cacheprovider
fi

section "Git hook"
if [[ -x .githooks/pre-commit ]]; then pass ".githooks/pre-commit is executable"
else fail ".githooks/pre-commit is missing or not executable" "chmod +x .githooks/pre-commit"; fi
if in_ci; then skip "core.hooksPath"
elif [[ "$(git config core.hooksPath)" == .githooks ]]; then pass "git uses .githooks"
else fail "git is not using .githooks" "git config core.hooksPath .githooks"; fi
warn_uncommitted

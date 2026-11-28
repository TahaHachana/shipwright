# Stage 4 — Tests

check_python_project

section "Test layout"
if compgen -G "tests/test_*.py" >/dev/null; then pass "tests live in tests/"
else fail "no tests/test_*.py files" "create tests/test_core.py (task 4.2)"; fi
if toml_table pyproject.toml dependency-groups | grep -q '"pytest'; then pass "pytest is a development dependency (dependency group)"
else fail "pytest is not in [dependency-groups]" "uv add --dev pytest"; fi
if toml_table pyproject.toml project | sed -n '/^dependencies/,/\]/p' | grep -q pytest; then
    fail "pytest is a runtime dependency" "users don't need it: uv remove pytest && uv add --dev pytest"
else
    pass "pytest is not a runtime dependency"
fi
if cmp -s tests/data/vectors.json "$SHIPWRIGHT_ROOT/src/spec/vectors.json"; then
    pass "tests/data/vectors.json matches the official spec"
else
    fail "tests/data/vectors.json is missing or differs from the spec" "download it again (task 4.3) and don't edit it"
fi

section "Running the tests"
check_run "uv run pytest" "fix the failing tests above" uv run --quiet pytest -q
collected="$(uv run --quiet pytest --collect-only -q 2>/dev/null)"
if grep -q '^src/.*\.py::' <<<"$collected"; then pass "docstring examples run as doctests"
else fail "no doctests collected" "add --doctest-modules and src to the pytest configuration (task 4.4)"; fi
warn_uncommitted

# Stage 10 — Packaging & publishing

check_python_project
name="$(project_field name)"

section "Names"
if [[ -n "$name" && "$name" != slug ]]; then pass "the distribution has a unique name ($name)"
else fail "the name 'slug' is already taken on PyPI" "rename it, e.g. yourhandle-slug, and keep the import name with module-name"; fi
check_run "import slug still works" 'set module-name = "slug" under [tool.uv.build-backend]' \
    uv run --quiet python -c "import slug"
check_run "slug --version still works" "importlib.metadata.version() needs the new distribution name" \
    uv run --quiet slug --version

section "Metadata"
for key in description readme license requires-python; do
    check_grep pyproject.toml "^$key *=" "[project] $key"
done
check_grep pyproject.toml '^classifiers *=' "[project] classifiers"
check_grep pyproject.toml 'Typing :: Typed' "the Typing :: Typed classifier"
check_grep pyproject.toml '^\[project\.urls\]' "[project.urls] links to the repository"

section "Build"
dist="$SHIPWRIGHT_TMP/dist"
check_run "uv build" "fix the build errors above" uv build --quiet --out-dir "$dist"
wheel="$(compgen -G "$dist/*.whl" | head -n 1)"
sdist="$(compgen -G "$dist/*.tar.gz" | head -n 1)"
if [[ -n "$wheel" ]]; then
    contents="$(uv run --quiet --no-project python -c 'import sys, zipfile; print("\n".join(zipfile.ZipFile(sys.argv[1]).namelist()))' "$wheel")"
    if grep -q '^slug/py.typed$' <<<"$contents"; then pass "the wheel contains slug/py.typed"
    else fail "the wheel has no slug/py.typed" "type checkers would ignore your hints"; fi
    if grep -q 'dist-info/licenses/' <<<"$contents"; then pass "the wheel contains the license"
    else fail "the wheel has no license file" 'license-files = ["LICENSE"]'; fi
fi
if [[ -n "$sdist" ]] && tar -tzf "$sdist" | grep -q '/tests/'; then pass "the sdist contains the tests"
else fail "the sdist has no tests" 'source-include = ["tests/**"] under [tool.uv.build-backend]'; fi
if [[ -n "$wheel" ]]; then
    check_run "twine check" "fix the metadata problems above" uvx --quiet twine check --strict "$dist"/*
fi

section "TestPyPI"
check_grep pyproject.toml 'test\.pypi\.org' "TestPyPI is configured as an index" "see task 10.4"
if ! in_ci && [[ -n "$name" ]]; then
    if curl -fsS "https://test.pypi.org/pypi/$name/json" >/dev/null 2>&1; then pass "$name is on TestPyPI"
    else warn "$name is not on TestPyPI yet" "uv build && uv publish --index testpypi"; fi
fi
warn_uncommitted

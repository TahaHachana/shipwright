# Stage 5 — Using libraries

check_python_project

section "Dependencies"
deps="$(toml_table pyproject.toml project | sed -n '/^dependencies/,/\]/p')"
if grep -qiE '"(anyascii|text-unidecode)' <<<"$deps"; then
    pass "a transliteration package is a runtime dependency"
elif grep -qi '"unidecode' <<<"$deps"; then
    warn "Unidecode is GPL-licensed" "your MIT package would push GPL obligations onto its users; consider anyascii (ISC)"
else
    fail "no transliteration package in [project] dependencies" "uv add anyascii"
fi
check_run "uv.lock is up to date" "run: uv lock" uv lock --check --quiet
check_tracked uv.lock

section "Behaviour (all spec vectors, including Unicode)"
probe_spec "slugify matches the full spec" 1
check_run "uv run pytest" "fix the failing tests above (did you remove the skip?)" uv run --quiet pytest -q
warn_uncommitted

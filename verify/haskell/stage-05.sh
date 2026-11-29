# Stage 5 — Using libraries

check_cabal_package

section "Dependencies"
if depends_on '^library$' 'unidecode|text-icu'; then
    pass "a transliteration package is a dependency of the library"
else
    fail "no transliteration package in the library's build-depends" "add unidecode (task 5.2)"
fi
unbounded="$(build_depends '^library$' | grep -Ev '<|\^>=|==' || true)"
if [[ -z "$unbounded" ]]; then
    pass "every dependency of the library has an upper bound"
else
    fail "dependencies without an upper bound: $(tr '\n' ' ' <<<"$unbounded")" "use ^>= or a < bound (task 5.3)"
fi
if grep -Eq '^index-state:' cabal.project 2>/dev/null || [[ -f cabal.project.freeze ]]; then
    pass "the dependency versions are pinned (index-state or a freeze file)"
else
    fail "nothing pins the dependency versions" "add index-state to cabal.project (task 5.4)"
fi

section "Behaviour (all spec vectors, including Unicode)"
probe_spec "slugify matches the full spec" 1
build_and_test
warn_uncommitted

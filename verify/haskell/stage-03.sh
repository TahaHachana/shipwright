# Stage 3 — The library

check_cabal_package
module=src/Text/Slug.hs

# The text between `module Text.Slug` and `where`: the export list.
exports="$(awk '/^module Text\.Slug/ { inside = 1 } inside { print } inside && /where/ { exit }' "$module" 2>/dev/null)"

section "API"
check_file "$module" "the library's main module is Text.Slug, in src/Text/Slug.hs"
if grep -q '(' <<<"$exports"; then pass "Text.Slug has an export list"
else fail "Text.Slug has no export list" "list what you export: module Text.Slug (slugify, ...) where"; fi
for name in slugify slugifyWith Options defaultOptions setSeparator setMaxLength setKeepCase mkSeparator; do
    if grep -Eq "(^|[^A-Za-z0-9_'])$name([^A-Za-z0-9_']|$)" <<<"$exports"; then pass "Text.Slug exports $name"
    else fail "Text.Slug doesn't export $name" "see the API in task 3.1"; fi
done
if grep -Eq 'Options *\(' <<<"$exports"; then
    fail "Text.Slug exports the constructor of Options" "export Options alone, not Options(..), so invalid options can't be built"
else
    pass "the Options constructor is hidden"
fi

section "Docs"
check_haddock "lib:$(package_name)"

section "Behaviour (spec vectors, ASCII only)"
probe_spec "slugify matches the spec for ASCII input" 0
warn_uncommitted

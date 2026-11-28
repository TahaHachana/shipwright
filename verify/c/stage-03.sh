# Stage 3 — The library

check_cmake_project

section "Public API"
for name in slug_options_default slug_options_validate slug_slugify_with slug_slugify slug_free slug_status_message; do
    check_grep include/slug/slug.h "[ *]$name\\(" "slug.h declares $name"
done
check_grep include/slug/slug.h '__cplusplus' "slug.h can be included from C++ (extern \"C\")"
if grep -q 'slug__truncate\|static ' include/slug/slug.h; then
    warn "slug.h mentions internal helpers" "keep internals in src/ (task 3.2)"
fi
configure_and_build

section "Behaviour (spec vectors, ASCII only)"
probe_spec "the library matches the spec for ASCII input" 0
warn_uncommitted

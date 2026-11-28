# Stage 3 — The library

check_cmake_project
header=include/slug/slug.hpp

section "Public API"
check_grep "$header" 'namespace slug' "everything lives in namespace slug"
check_grep "$header" 'class [A-Z_ ]*InvalidSeparator *: *public std::invalid_argument' \
    "InvalidSeparator derives from std::invalid_argument"
check_grep "$header" 'class [A-Z_ ]*Options' "class Options exists"
check_grep "$header" 'slugify\(std::string_view' "slugify takes a std::string_view"
check_grep "$header" 'pragma once|#ifndef' "the header has an include guard"
if [[ -f src/slug_internal.hpp ]] && grep -q 'namespace slug::detail\|namespace detail' src/slug_internal.hpp; then
    pass "internals live in slug::detail, outside the public header"
else
    warn "no internal header with slug::detail" "keep helpers like truncate out of the public header (task 3.2)"
fi
configure_and_build

section "Behaviour (spec vectors, ASCII only)"
probe_spec "the library matches the spec for ASCII input" 0
warn_uncommitted

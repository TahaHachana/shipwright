// Internal functions, shared by the library and its tests. Not part of the
// public API, never installed.
#pragma once

#include <cstddef>
#include <string_view>

namespace slug::detail {

// Length of @p slug cut to at most @p max_len characters, preferring a word
// boundary.
std::size_t truncate(std::string_view slug, std::size_t max_len, char separator) noexcept;

} // namespace slug::detail

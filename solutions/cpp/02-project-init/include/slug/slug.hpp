/// @file slug.hpp
/// @brief Turn arbitrary text into clean, URL-friendly slugs.
#pragma once

#include <string_view>

namespace slug {

/// The library version, such as "0.1.0".
std::string_view version() noexcept;

} // namespace slug

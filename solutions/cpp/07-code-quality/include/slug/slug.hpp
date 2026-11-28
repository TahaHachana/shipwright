/// @file slug.hpp
/// @brief Turn arbitrary text into clean, URL-friendly slugs.
///
/// @code
/// slug::slugify("Hello, World!");                                  // "hello-world"
/// slug::slugify("one two three", slug::Options{}.separator('_').max_len(9)); // "one_two"
/// @endcode
#pragma once

#include <cstddef>
#include <optional>
#include <stdexcept>
#include <string>
#include <string_view>

namespace slug {

/// Thrown by Options::separator(char) for a character that is not ASCII
/// punctuation. It is a std::invalid_argument, so generic handlers catch it.
class InvalidSeparator : public std::invalid_argument {
  public:
    explicit InvalidSeparator(char separator);

    /// The rejected character.
    [[nodiscard]] char separator() const noexcept { return separator_; }

  private:
    char separator_;
};

/// Settings for slugify(). The setters validate their argument and return
/// `*this`, so they chain: `slug::Options{}.separator('_').max_len(20)`.
class Options {
  public:
    /// Put @p separator between words instead of '-'.
    /// @throws InvalidSeparator unless @p separator is ASCII punctuation.
    Options &separator(char separator);

    /// Limit slugs to @p max_len characters, cut at the last word boundary that
    /// fits; a single longer word is cut mid-word.
    Options &max_len(std::size_t max_len) noexcept;

    /// Keep the original letter case instead of lowercasing.
    Options &keep_case(bool keep_case = true) noexcept;

    [[nodiscard]] char separator() const noexcept { return separator_; }
    [[nodiscard]] std::optional<std::size_t> max_len() const noexcept { return max_len_; }
    [[nodiscard]] bool keep_case() const noexcept { return keep_case_; }

  private:
    char separator_ = '-';
    std::optional<std::size_t> max_len_;
    bool keep_case_ = false;
};

/// Slugify @p text (UTF-8).
///
/// The text is first transliterated to ASCII ("Crème" becomes "Creme"). Then
/// every run of characters that are not ASCII letters or digits becomes a
/// single separator, and separators at both ends are removed. Malformed UTF-8
/// is treated like punctuation.
[[nodiscard]] std::string slugify(std::string_view text, const Options &options = {});

/// The library version, such as "0.1.0".
[[nodiscard]] std::string_view version() noexcept;

} // namespace slug

#include "slug/slug.hpp"

#include <cstdint>

#include "slug_internal.hpp"

// anyascii is a C library, and its header doesn't say so: without
// extern "C", C++ would look for a mangled (C++) symbol and fail to link.
extern "C" {
#include <anyascii.h>
}

namespace slug {
namespace {

constexpr std::string_view ascii_punctuation = "!\"#$%&'()*+,-./:;<=>?@[\\]^_`{|}~";

// Not std::isalnum()/std::tolower(): those depend on the C locale.
constexpr bool is_ascii_alnum(char c) noexcept {
    return (c >= '0' && c <= '9') || (c >= 'A' && c <= 'Z') || (c >= 'a' && c <= 'z');
}

constexpr char ascii_lower(char c) noexcept {
    return (c >= 'A' && c <= 'Z') ? static_cast<char>(c - 'A' + 'a') : c;
}

std::string describe(char c) {
    if (c >= ' ' && c <= '~') {
        return std::string{'\'', c, '\''};
    }
    constexpr std::string_view hex = "0123456789abcdef";
    const auto byte = static_cast<unsigned char>(c);
    return std::string{"byte 0x"} + hex[byte >> 4U] + hex[byte & 0xFU];
}

// Decode the UTF-8 sequence at text[i] and advance i past it. A malformed byte
// yields U+FFFD and advances by one byte, so any input makes progress.
std::uint32_t next_code_point(std::string_view text, std::size_t &i) noexcept {
    const auto byte = [&](std::size_t k) -> std::uint32_t {
        return i + k < text.size() ? static_cast<unsigned char>(text[i + k]) : 0U;
    };
    const std::uint32_t lead = byte(0);
    std::uint32_t cp = lead;
    std::size_t n = 1;
    if (lead >= 0xC2U && lead <= 0xDFU) {
        cp = lead & 0x1FU;
        n = 2;
    } else if (lead >= 0xE0U && lead <= 0xEFU) {
        cp = lead & 0x0FU;
        n = 3;
    } else if (lead >= 0xF0U && lead <= 0xF4U) {
        cp = lead & 0x07U;
        n = 4;
    } else if (lead >= 0x80U) {
        ++i;
        return 0xFFFDU;
    }
    for (std::size_t k = 1; k < n; ++k) {
        if ((byte(k) & 0xC0U) != 0x80U) { // also catches the end of the text
            ++i;
            return 0xFFFDU;
        }
        cp = (cp << 6U) | (byte(k) & 0x3FU);
    }
    // Reject overlong forms, surrogates and values beyond U+10FFFF.
    if ((n == 3 && cp < 0x800U) || (n == 4 && (cp < 0x10000U || cp > 0x10FFFFU)) ||
        (cp >= 0xD800U && cp <= 0xDFFFU)) {
        ++i;
        return 0xFFFDU;
    }
    i += n;
    return cp;
}

// Step 1: the ASCII transliteration of one code point (possibly empty).
std::string_view transliterate(std::uint32_t cp, const char &single) noexcept {
    if (cp < 0x80U) {
        return {&single, 1};
    }
    const char *ascii = nullptr;
    const std::size_t len = anyascii(cp, &ascii);
    return {ascii, len};
}

} // namespace

InvalidSeparator::InvalidSeparator(char separator)
    : std::invalid_argument("invalid separator " + describe(separator) +
                            ": expected an ASCII punctuation character"),
      separator_(separator) {}

Options &Options::separator(char separator) {
    // A string_view of a literal excludes its terminator, so '\0' isn't found.
    if (ascii_punctuation.find(separator) == std::string_view::npos) {
        throw InvalidSeparator(separator);
    }
    separator_ = separator;
    return *this;
}

Options &Options::max_len(std::size_t max_len) noexcept {
    max_len_ = max_len;
    return *this;
}

Options &Options::keep_case(bool keep_case) noexcept {
    keep_case_ = keep_case;
    return *this;
}

namespace detail {

std::size_t truncate(std::string_view slug, std::size_t max_len, char separator) noexcept {
    if (slug.size() <= max_len) {
        return slug.size();
    }
    if (slug[max_len] == separator) {
        return max_len;
    }
    const auto end = slug.substr(0, max_len).rfind(separator);
    return end == std::string_view::npos ? max_len : end;
}

} // namespace detail

std::string slugify(std::string_view text, const Options &options) {
    std::string slug;
    slug.reserve(text.size()); // a guess: transliteration can make text longer
    bool pending_separator = false;
    for (std::size_t i = 0; i < text.size();) {
        const std::uint32_t cp = next_code_point(text, i);
        const char single = static_cast<char>(cp);
        // Steps 2-4: lowercase, split into words, join with the separator.
        for (const char c : transliterate(cp, single)) {
            if (!is_ascii_alnum(c)) {
                pending_separator = true;
                continue;
            }
            if (pending_separator && !slug.empty()) {
                slug.push_back(options.separator());
            }
            pending_separator = false;
            slug.push_back(options.keep_case() ? c : ascii_lower(c));
        }
    }
    // Step 5.
    if (const auto max_len = options.max_len()) {
        slug.resize(detail::truncate(slug, *max_len, options.separator()));
    }
    return slug;
}

std::string_view version() noexcept {
    return SLUG_VERSION;
}

} // namespace slug

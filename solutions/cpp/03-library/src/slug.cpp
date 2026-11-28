#include "slug/slug.hpp"

#include "slug_internal.hpp"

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
    slug.reserve(text.size()); // never longer than the input, for now
    bool pending_separator = false;
    for (const char c : text) {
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
    if (const auto max_len = options.max_len()) {
        slug.resize(detail::truncate(slug, *max_len, options.separator()));
    }
    return slug;
}

std::string_view version() noexcept {
    return SLUG_VERSION;
}

} // namespace slug

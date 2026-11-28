// Shipwright probe: the official spec vectors, through the reader's API.
#include <cstddef>
#include <iostream>
#include <optional>
#include <stdexcept>
#include <string_view>
#include <type_traits>
#include <vector>

#include "slug/slug.hpp"

static_assert(std::is_base_of_v<std::invalid_argument, slug::InvalidSeparator>,
              "slug::InvalidSeparator must derive from std::invalid_argument");

namespace {

struct Vector {
    std::string_view name;
    std::string_view input;
    char separator;
    std::optional<std::size_t> max_len;
    bool keep_case;
    std::string_view expected;
    bool unicode;
};

#include "vectors.inc"

} // namespace

int main() {
    int total = 0;
    int failures = 0;

    ++total;
    if (slug::slugify("Hello World") != "hello-world") {
        ++failures;
        std::cout << "slugify(\"Hello World\") with default options failed\n";
    }

    for (const auto &v : vectors) {
#ifndef PROBE_UNICODE
        if (v.unicode) {
            continue;
        }
#endif
        ++total;
        try {
            auto options = slug::Options{}.separator(v.separator).keep_case(v.keep_case);
            if (v.max_len) {
                options.max_len(*v.max_len);
            }
            const auto got = slug::slugify(v.input, options);
            if (got != v.expected) {
                ++failures;
                std::cout << v.name << ": input \"" << v.input << "\" gave \"" << got
                          << "\", expected \"" << v.expected << "\"\n";
            }
        } catch (const std::exception &error) {
            ++failures;
            std::cout << v.name << ": threw " << error.what() << '\n';
        }
    }

    for (const auto separator : invalid_separators) {
        ++total;
        try {
            slug::Options{}.separator(separator[0]);
            ++failures;
            std::cout << "separator \"" << separator << "\" was accepted but must be rejected\n";
        } catch (const slug::InvalidSeparator &) {
        }
    }

    if (failures > 0) {
        std::cout << failures << " of " << total << " spec checks failed\n";
        return 1;
    }
    std::cout << total << " spec checks passed\n";
    return 0;
}

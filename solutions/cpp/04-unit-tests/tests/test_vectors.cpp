// The shared spec vectors, generated into vectors.inc from tests/data/vectors.json.
#include <cstddef>
#include <optional>
#include <string_view>
#include <vector>

#include <catch2/catch_test_macros.hpp>

#include "slug/slug.hpp"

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

TEST_CASE("spec vectors") {
    for (const auto &v : vectors) {
        if (v.unicode) {
            continue; // transliteration arrives in stage 5
        }
        DYNAMIC_SECTION(v.name) {
            auto options = slug::Options{}.separator(v.separator).keep_case(v.keep_case);
            if (v.max_len) {
                options.max_len(*v.max_len);
            }
            CHECK(slug::slugify(v.input, options) == v.expected);
        }
    }
}

TEST_CASE("spec invalid separators") {
    for (const auto separator : invalid_separators) {
        CAPTURE(separator);
        CHECK_THROWS_AS(slug::Options{}.separator(separator[0]), slug::InvalidSeparator);
    }
}

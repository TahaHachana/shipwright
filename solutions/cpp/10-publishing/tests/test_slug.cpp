// Unit tests, including the internal slug::detail::truncate.
#include <catch2/catch_test_macros.hpp>
#include <catch2/generators/catch_generators.hpp>

#include "slug/slug.hpp"
#ifdef SLUG_TEST_INTERNALS
#include "slug_internal.hpp"
#endif

TEST_CASE("the default separator is a dash") {
    CHECK(slug::slugify("a b") == "a-b");
}

TEST_CASE("ASCII punctuation separators are accepted") {
    const char separator = GENERATE('-', '_', '.', '~', '+');
    CHECK(slug::slugify("a b", slug::Options{}.separator(separator)) ==
          std::string{'a', separator, 'b'});
}

TEST_CASE("other separators are rejected") {
    const char separator = GENERATE('x', 'A', '5', ' ', '\0');
    slug::Options options;
    CHECK_THROWS_AS(options.separator(separator), slug::InvalidSeparator);
    CHECK(options.separator() == '-'); // unchanged after a failed call
}

TEST_CASE("InvalidSeparator carries the character and a message") {
    try {
        slug::Options{}.separator('x');
        FAIL("expected an exception");
    } catch (const slug::InvalidSeparator &error) {
        CHECK(error.separator() == 'x');
        CHECK(std::string{error.what()}.find("'x'") != std::string::npos);
    }
}

TEST_CASE("non-ASCII letters are transliterated") {
    CHECK(slug::slugify("caf\xc3\xa9 au lait") == "cafe-au-lait");
}

TEST_CASE("malformed UTF-8 acts as a separator") {
    // A lone continuation byte, a truncated sequence, an overlong '/'.
    CHECK(slug::slugify("a\x80"
                        "b\xe2\x82"
                        "c\xc0\xaf"
                        "d") == "a-b-c-d");
}

TEST_CASE("the output can be longer than the input") {
    // Each 4-byte emoji becomes a 10-character name.
    CHECK(slug::slugify("\xf0\x9f\x98\x80\xf0\x9f\x98\x80") == "grinning-grinning");
}

TEST_CASE("a string_view is not a C string") {
    // Embedded NUL bytes and views into larger strings work.
    using namespace std::string_view_literals;
    CHECK(slug::slugify("a\0b"sv) == "a-b");
    CHECK(slug::slugify(std::string_view{"Hello World"}.substr(0, 5)) == "hello");
}

#ifdef SLUG_TEST_INTERNALS
TEST_CASE("truncate prefers word boundaries") {
    struct Case {
        std::string_view slug;
        std::size_t max_len;
        std::size_t expected;
    };
    const auto c = GENERATE(values<Case>({
        {"hello-world", 11, 11},
        {"hello-world", 5, 5},
        {"hello-world", 6, 5},
        {"hello-world", 8, 5},
        {"hello", 3, 3},
        {"hello", 0, 0},
        {"", 3, 0},
    }));
    CAPTURE(c.slug, c.max_len);
    CHECK(slug::detail::truncate(c.slug, c.max_len, '-') == c.expected);
}
#endif

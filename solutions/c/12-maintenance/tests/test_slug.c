/*
 * Unit tests and the shared spec vectors. C has no standard test framework;
 * a counter and a CHECK macro are enough, and CTest runs the program.
 */
#include <stdbool.h>
#include <stdio.h>
#include <string.h>

#include "slug/slug.h"
#ifdef SLUG_TEST_INTERNALS
#include "slug_internal.h"
#endif

static int checks;
static int failures;

#define CHECK(condition, ...)                                                                      \
    do {                                                                                           \
        checks++;                                                                                  \
        if (!(condition)) {                                                                        \
            failures++;                                                                            \
            fprintf(stderr, "%s:%d: ", __FILE__, __LINE__);                                        \
            fprintf(stderr, __VA_ARGS__);                                                          \
            fputc('\n', stderr);                                                                   \
        }                                                                                          \
    } while (0)

/* Slugify with options; returns a string to free, or NULL on error. */
static char *slugify(const char *text, char separator, size_t max_len, bool keep_case) {
    slug_options options = slug_options_default();
    options.separator = separator;
    options.max_len = max_len;
    options.keep_case = keep_case;
    char *out = NULL;
    return slug_slugify_with(text, &options, &out) == SLUG_OK ? out : NULL;
}

static void test_defaults(void) {
    char *s = slug_slugify("a b");
    CHECK(s != NULL && strcmp(s, "a-b") == 0, "default separator: got %s", s ? s : "NULL");
    slug_free(s);
}

static void test_separators(void) {
    const char accepted[] = "-_.~+";
    for (const char *p = accepted; *p != '\0'; p++) {
        slug_options options = slug_options_default();
        options.separator = *p;
        CHECK(slug_options_validate(&options) == SLUG_OK, "separator '%c' rejected", *p);
    }
    const char rejected[] = {'x', 'A', '5', ' ', '\0'};
    for (size_t i = 0; i < sizeof rejected; i++) {
        slug_options options = slug_options_default();
        options.separator = rejected[i];
        CHECK(slug_options_validate(&options) == SLUG_INVALID_SEPARATOR,
              "separator 0x%02x accepted", (unsigned)rejected[i]);
    }
}

static void test_failure_leaves_out_untouched(void) {
    slug_options options = slug_options_default();
    options.separator = 'x';
    char sentinel[] = "untouched";
    char *out = sentinel;
    CHECK(slug_slugify_with("a b", &options, &out) == SLUG_INVALID_SEPARATOR, "expected an error");
    CHECK(out == sentinel, "out was modified on failure");
}

static void test_transliteration(void) {
    char *s = slug_slugify("caf\xc3\xa9 au lait");
    CHECK(s != NULL && strcmp(s, "cafe-au-lait") == 0, "got %s", s ? s : "NULL");
    slug_free(s);
}

static void test_malformed_utf8_is_a_separator(void) {
    /* A lone continuation byte, a truncated sequence, an overlong '/'. */
    char *s = slug_slugify("a\x80"
                           "b\xe2\x82"
                           "c\xc0\xaf"
                           "d");
    CHECK(s != NULL && strcmp(s, "a-b-c-d") == 0, "got %s", s ? s : "NULL");
    slug_free(s);
}

static void test_output_can_grow(void) {
    /* Each 4-byte emoji becomes a 10-character name, then a word. */
    char *s = slug_slugify("\xf0\x9f\x98\x80\xf0\x9f\x98\x80\xf0\x9f\x98\x80");
    CHECK(s != NULL && strcmp(s, "grinning-grinning-grinning") == 0, "got %s", s ? s : "NULL");
    slug_free(s);
}

#ifdef SLUG_TEST_INTERNALS
static void test_truncate(void) {
    static const struct {
        const char *slug;
        size_t max_len;
        size_t expected;
    } cases[] = {
        {"hello-world", 11, 11},
        {"hello-world", 5, 5},
        {"hello-world", 6, 5},
        {"hello-world", 8, 5},
        {"hello", 3, 3},
        {"hello", 0, 0},
        {"", 3, 0},
    };
    for (size_t i = 0; i < sizeof cases / sizeof cases[0]; i++) {
        size_t got = slug__truncate(cases[i].slug, strlen(cases[i].slug), cases[i].max_len, '-');
        CHECK(got == cases[i].expected, "truncate(\"%s\", %zu) = %zu, expected %zu", cases[i].slug,
              cases[i].max_len, got, cases[i].expected);
    }
}
#endif

struct vector {
    const char *name;
    const char *input;
    char separator;
    size_t max_len;
    bool keep_case;
    const char *expected;
    bool unicode;
};

#include "vectors.inc" /* generated from tests/data/vectors.json */

static void test_spec_vectors(void) {
    for (size_t i = 0; i < sizeof vectors / sizeof vectors[0]; i++) {
        const struct vector *v = &vectors[i];
        char *got = slugify(v->input, v->separator, v->max_len, v->keep_case);
        CHECK(got != NULL && strcmp(got, v->expected) == 0, "%s: got \"%s\", expected \"%s\"",
              v->name, got ? got : "NULL", v->expected);
        slug_free(got);
    }
    for (size_t i = 0; i < sizeof invalid_separators / sizeof invalid_separators[0]; i++) {
        slug_options options = slug_options_default();
        options.separator = invalid_separators[i][0];
        CHECK(slug_options_validate(&options) == SLUG_INVALID_SEPARATOR,
              "separator \"%s\" accepted", invalid_separators[i]);
    }
}

int main(void) {
    test_defaults();
    test_separators();
    test_failure_leaves_out_untouched();
    test_transliteration();
    test_malformed_utf8_is_a_separator();
    test_output_can_grow();
#ifdef SLUG_TEST_INTERNALS
    test_truncate();
#endif
    test_spec_vectors();
    printf("%d checks, %d failures\n", checks, failures);
    return failures == 0 ? 0 : 1;
}

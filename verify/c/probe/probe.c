/* Shipwright probe: the official spec vectors, through the reader's API. */
#include <stdbool.h>
#include <stdio.h>
#include <string.h>

#include "slug/slug.h"

struct vector {
    const char *name;
    const char *input;
    char separator;
    size_t max_len;
    bool keep_case;
    const char *expected;
    bool unicode;
};

#include "vectors.inc"

int main(void) {
    int total = 0;
    int failures = 0;

    total++;
    char *simple = slug_slugify("Hello World");
    if (simple == NULL || strcmp(simple, "hello-world") != 0) {
        failures++;
        printf("slug_slugify(\"Hello World\") gave \"%s\"\n", simple ? simple : "NULL");
    }
    slug_free(simple);

    for (size_t i = 0; i < sizeof vectors / sizeof vectors[0]; i++) {
        const struct vector *v = &vectors[i];
#ifndef PROBE_UNICODE
        if (v->unicode) {
            continue;
        }
#endif
        total++;
        slug_options options = slug_options_default();
        options.separator = v->separator;
        options.max_len = v->max_len;
        options.keep_case = v->keep_case;
        char *out = NULL;
        slug_status status = slug_slugify_with(v->input, &options, &out);
        if (status != SLUG_OK || out == NULL || strcmp(out, v->expected) != 0) {
            failures++;
            printf("%s: input \"%s\" gave \"%s\" (status %d), expected \"%s\"\n", v->name, v->input,
                   out ? out : "NULL", (int)status, v->expected);
        }
        slug_free(out);
    }

    for (size_t i = 0; i < sizeof invalid_separators / sizeof invalid_separators[0]; i++) {
        total++;
        slug_options options = slug_options_default();
        options.separator = invalid_separators[i][0];
        if (slug_options_validate(&options) != SLUG_INVALID_SEPARATOR) {
            failures++;
            printf("separator \"%s\" was accepted but must be rejected\n", invalid_separators[i]);
        }
    }

    if (failures > 0) {
        printf("%d of %d spec checks failed\n", failures, total);
        return 1;
    }
    printf("%d spec checks passed\n", total);
    return 0;
}

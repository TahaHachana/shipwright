#include "slug/slug.h"

#include <stdlib.h>
#include <string.h>

#include "slug_internal.h"

static const char ascii_punctuation[] = "!\"#$%&'()*+,-./:;<=>?@[\\]^_`{|}~";

/* Not isalnum()/tolower(): those depend on the C locale. */
static bool is_ascii_alnum(unsigned char c) {
    return (c >= '0' && c <= '9') || (c >= 'A' && c <= 'Z') || (c >= 'a' && c <= 'z');
}

static char ascii_lower(char c) {
    return (c >= 'A' && c <= 'Z') ? (char)(c - 'A' + 'a') : c;
}

slug_options slug_options_default(void) {
    slug_options options = {'-', SLUG_NO_MAX_LEN, false};
    return options;
}

slug_status slug_options_validate(const slug_options *options) {
    /* strchr() would find the terminating NUL, so check '\0' separately. */
    if (options->separator == '\0' || strchr(ascii_punctuation, options->separator) == NULL) {
        return SLUG_INVALID_SEPARATOR;
    }
    return SLUG_OK;
}

size_t slug__truncate(const char *slug, size_t len, size_t max_len, char separator) {
    if (len <= max_len) {
        return len;
    }
    if (slug[max_len] == separator) {
        return max_len;
    }
    for (size_t i = max_len; i > 0; i--) {
        if (slug[i - 1] == separator) {
            return i - 1;
        }
    }
    return max_len;
}

slug_status slug_slugify_with(const char *text, const slug_options *options, char **out) {
    slug_status status = slug_options_validate(options);
    if (status != SLUG_OK) {
        return status;
    }

    /* The slug is never longer than the text: each byte becomes at most one byte. */
    char *slug = malloc(strlen(text) + 1);
    if (slug == NULL) {
        return SLUG_OUT_OF_MEMORY;
    }

    size_t len = 0;
    bool pending_separator = false;
    for (const unsigned char *p = (const unsigned char *)text; *p != '\0'; p++) {
        if (!is_ascii_alnum(*p)) {
            pending_separator = true;
            continue;
        }
        if (pending_separator && len > 0) {
            slug[len++] = options->separator;
        }
        pending_separator = false;
        slug[len++] = options->keep_case ? (char)*p : ascii_lower((char)*p);
    }

    if (options->max_len != SLUG_NO_MAX_LEN) {
        len = slug__truncate(slug, len, options->max_len, options->separator);
    }
    slug[len] = '\0';
    *out = slug;
    return SLUG_OK;
}

char *slug_slugify(const char *text) {
    slug_options options = slug_options_default();
    char *slug = NULL;
    (void)slug_slugify_with(text, &options, &slug); /* only fails when out of memory */
    return slug;
}

void slug_free(char *slug) {
    free(slug);
}

const char *slug_status_message(slug_status status) {
    switch (status) {
    case SLUG_OK:
        return "success";
    case SLUG_INVALID_SEPARATOR:
        return "invalid separator: expected an ASCII punctuation character";
    case SLUG_OUT_OF_MEMORY:
        return "out of memory";
    }
    return "unknown status";
}

const char *slug_version(void) {
    return SLUG_VERSION;
}

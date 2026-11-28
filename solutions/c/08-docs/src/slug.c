#include "slug/slug.h"

#include <stdint.h>
#include <stdlib.h>
#include <string.h>

#include "anyascii.h"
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

/* A growable output buffer: transliteration can make text longer. */
struct buffer {
    char *data;
    size_t len;
    size_t cap;
};

static bool buffer_push(struct buffer *b, char c) {
    if (b->len + 1 >= b->cap) { /* keep room for the terminating NUL */
        size_t cap = b->cap * 2;
        char *data = realloc(b->data, cap);
        if (data == NULL) {
            return false;
        }
        b->data = data;
        b->cap = cap;
    }
    b->data[b->len++] = c;
    return true;
}

/*
 * Decode the UTF-8 sequence at *p and advance past it. A malformed byte
 * yields U+FFFD and advances by one byte, so any input makes progress.
 */
static uint32_t next_code_point(const unsigned char **p) {
    const unsigned char *s = *p;
    uint32_t lead = s[0];
    uint32_t cp = lead;
    size_t n = 1;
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
        *p = s + 1;
        return 0xFFFDU;
    }
    for (size_t i = 1; i < n; i++) {
        uint32_t byte = s[i];
        if ((byte & 0xC0U) != 0x80U) { /* also stops at the terminating NUL */
            *p = s + 1;
            return 0xFFFDU;
        }
        cp = (cp << 6U) | (byte & 0x3FU);
    }
    /* Reject overlong forms, surrogates and values beyond U+10FFFF. */
    if ((n == 3 && cp < 0x800U) || (n == 4 && (cp < 0x10000U || cp > 0x10FFFFU)) ||
        (cp >= 0xD800U && cp <= 0xDFFFU)) {
        *p = s + 1;
        return 0xFFFDU;
    }
    *p = s + n;
    return cp;
}

slug_status slug_slugify_with(const char *text, const slug_options *options, char **out) {
    slug_status status = slug_options_validate(options);
    if (status != SLUG_OK) {
        return status;
    }

    struct buffer slug = {NULL, 0, strlen(text) + 16};
    slug.data = malloc(slug.cap);
    if (slug.data == NULL) {
        return SLUG_OUT_OF_MEMORY;
    }

    bool pending_separator = false;
    const unsigned char *p = (const unsigned char *)text;
    while (*p != '\0') {
        /* Step 1: transliterate one code point to zero or more ASCII chars. */
        uint32_t cp = next_code_point(&p);
        char single = (char)cp;
        const char *ascii = &single;
        size_t ascii_len = 1;
        if (cp >= 0x80U) {
            ascii_len = anyascii(cp, &ascii);
        }
        /* Steps 2-4: lowercase, split into words, join with the separator. */
        for (size_t i = 0; i < ascii_len; i++) {
            unsigned char c = (unsigned char)ascii[i];
            if (!is_ascii_alnum(c)) {
                pending_separator = true;
                continue;
            }
            if ((pending_separator && slug.len > 0 && !buffer_push(&slug, options->separator)) ||
                !buffer_push(&slug, options->keep_case ? (char)c : ascii_lower((char)c))) {
                free(slug.data);
                return SLUG_OUT_OF_MEMORY;
            }
            pending_separator = false;
        }
    }

    /* Step 5. */
    if (options->max_len != SLUG_NO_MAX_LEN) {
        slug.len = slug__truncate(slug.data, slug.len, options->max_len, options->separator);
    }
    slug.data[slug.len] = '\0';
    *out = slug.data;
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

/**
 * @file slug.h
 * @brief Turn arbitrary text into clean, URL-friendly slugs.
 *
 * @code
 * char *s = slug_slugify("Hello, World!");   // "hello-world"
 * if (s != NULL) {
 *     puts(s);
 *     slug_free(s);
 * }
 * @endcode
 *
 * Text is UTF-8. Every string the library returns is allocated with malloc
 * and owned by the caller, who releases it with slug_free().
 */
#ifndef SLUG_SLUG_H
#define SLUG_SLUG_H

#include <stdbool.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/** Result of the functions that can fail. */
typedef enum slug_status {
    SLUG_OK = 0,            /**< Success. */
    SLUG_INVALID_SEPARATOR, /**< The separator is not ASCII punctuation. */
    SLUG_OUT_OF_MEMORY      /**< An allocation failed. */
} slug_status;

/** slug_options.max_len value meaning "no length limit". */
#define SLUG_NO_MAX_LEN ((size_t)-1)

/** Settings for slug_slugify_with(). Start from slug_options_default(). */
typedef struct slug_options {
    /** Placed between words: one ASCII punctuation character. Default '-'. */
    char separator;
    /**
     * Maximum slug length in bytes, cut at the last word boundary that fits;
     * a single longer word is cut mid-word. Default SLUG_NO_MAX_LEN.
     */
    size_t max_len;
    /** Keep the original letter case instead of lowercasing. Default false. */
    bool keep_case;
} slug_options;

/** The default options: '-' separator, no length limit, lowercase output. */
slug_options slug_options_default(void);

/**
 * Check @p options without slugifying anything.
 * @return SLUG_OK, or SLUG_INVALID_SEPARATOR.
 */
slug_status slug_options_validate(const slug_options *options);

/**
 * Slugify @p text with custom @p options.
 *
 * The text is first transliterated to ASCII ("Crème" becomes "Creme"). Then
 * every run of characters that are not ASCII letters or digits becomes a
 * single separator, and separators at both ends are removed. Malformed UTF-8
 * is treated like punctuation.
 *
 * @param text    NUL-terminated UTF-8 text. Must not be NULL.
 * @param options Must not be NULL.
 * @param out     On success, receives the slug; free it with slug_free().
 *                Left untouched on failure.
 * @return SLUG_OK, SLUG_INVALID_SEPARATOR or SLUG_OUT_OF_MEMORY.
 */
slug_status slug_slugify_with(const char *text, const slug_options *options, char **out);

/**
 * Slugify @p text with the default options.
 * @return The slug, to be freed with slug_free(), or NULL if out of memory.
 */
char *slug_slugify(const char *text);

/** Free a string returned by this library. NULL is allowed. */
void slug_free(char *slug);

/** A static, human-readable description of @p status. Never NULL. */
const char *slug_status_message(slug_status status);

/** The library version, such as "0.1.0". */
const char *slug_version(void);

#ifdef __cplusplus
}
#endif

#endif /* SLUG_SLUG_H */

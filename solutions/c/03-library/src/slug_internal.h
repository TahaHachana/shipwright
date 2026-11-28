/*
 * Internal functions, shared by the library and its tests. This header is
 * not part of the public API and is never installed.
 */
#ifndef SLUG_INTERNAL_H
#define SLUG_INTERNAL_H

#include <stddef.h>

/*
 * Cut a slug of @p len bytes to at most @p max_len bytes, preferring a word
 * boundary. Returns the new length; the caller writes the terminating NUL.
 */
size_t slug__truncate(const char *slug, size_t len, size_t max_len, char separator);

#endif /* SLUG_INTERNAL_H */

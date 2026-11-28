# Stage 3 — The library

<div class="stage-goal">

**Goal:** a C API implementing the [`slug` spec](../spec/slug.md) for ASCII text,
with documented ownership rules, status codes, and a clear line between public
and internal code.

**Why it matters:** a C API is a contract with no safety net. Who allocates, who
frees, what happens on failure, and what is public all have to be designed and
written down. Get it wrong and users get leaks, crashes and security bugs.

</div>

Transliteration comes in stage 5. For now, treat every non-ASCII byte like
punctuation, as the spec says.

## Task 3.1 — Design the API

The checker and your users rely on this API, in `include/slug/slug.h`:

```c
typedef enum slug_status {
    SLUG_OK = 0,
    SLUG_INVALID_SEPARATOR,
    SLUG_OUT_OF_MEMORY,
} slug_status;

#define SLUG_NO_MAX_LEN ((size_t)-1)

typedef struct slug_options {
    char separator;   /* ASCII punctuation, default '-' */
    size_t max_len;   /* SLUG_NO_MAX_LEN for no limit */
    bool keep_case;
} slug_options;

slug_options slug_options_default(void);
slug_status slug_options_validate(const slug_options *options);
slug_status slug_slugify_with(const char *text, const slug_options *options, char **out);
char *slug_slugify(const char *text);          /* NULL if out of memory */
void slug_free(char *slug);
const char *slug_status_message(slug_status status);
```

- [ ] every function that can fail returns a `slug_status`
- [ ] the header says who frees every returned pointer

<details class="hint">
<summary>Hint 1 — the design choices</summary>

- **The library allocates, the caller frees with `slug_free()`.** Not plain
  `free()`: on Windows, a DLL and the program can use different heaps.
- **Errors are status codes**, with `slug_status_message()` for humans. Results go
  through an out-parameter, and `*out` is untouched on failure.
- **`max_len` is a `size_t`**, so "negative length", an error in other
  tracks, can't even be expressed. Let the type system do the work.
- **`slug_options_default()`** gives callers a way to stay correct when a field
  is added later.

</details>

## Task 3.2 — Public and internal

Put the implementation in `src/slug.c`. Helpers that tests need but users must
not see, like the truncation function, go in `src/slug_internal.h`, which is
never installed. Name them with a double underscore (`slug__truncate`).

- [ ] `include/slug/slug.h` contains only the public API

## Task 3.3 — Implement the algorithm

Implement `slug_slugify_with` following the spec (steps 2–5), and
`slug_slugify` on top of it.

- [ ] `slug_slugify("  --Hello, World!--  ")` returns `"hello-world"`
- [ ] the code never calls `isalnum()` or `tolower()`

<details class="hint">
<summary>Hint 1 — why not isalnum()?</summary>

`<ctype.h>` functions depend on the C *locale*, and calling them with a negative
`char` (any non-ASCII byte, where `char` is signed) is undefined behaviour. Write
your own ASCII checks: `c >= 'a' && c <= 'z'`…

</details>

<details class="hint">
<summary>Hint 2 — the buffer</summary>

Each input byte produces at most one output byte, so `malloc(strlen(text) + 1)`
is always enough, for now. Walk the bytes once, with a *pending separator* flag
as in the other tracks.

</details>

<details class="hint">
<summary>Hint 3 — strchr and NUL</summary>

`strchr(punctuation, c)` is a neat validity test, but `strchr(s, '\0')` finds the
terminator and returns non-NULL. Reject `'\0'` first.

</details>

<details class="solution">
<summary>Solution for tasks 3.1–3.3</summary>

`include/slug/slug.h`:

```c
{{#include ../../solutions/c/03-library/include/slug/slug.h}}
```

`src/slug_internal.h`:

```c
{{#include ../../solutions/c/03-library/src/slug_internal.h}}
```

`src/slug.c`:

```c
{{#include ../../solutions/c/03-library/src/slug.c}}
```

In `CMakeLists.txt`, the library also needs its private include directory:
`target_include_directories(slug PUBLIC include PRIVATE src)`.

</details>

## Task 3.4 — Try it under the sanitizers

Write a throwaway `main` that calls every function, and compile it with
`-fsanitize=address,undefined`. Leaks, overflows and undefined behaviour are
reported at runtime.

```sh
cc -std=c11 -Wall -Wextra -fsanitize=address,undefined -Iinclude -Isrc \
   -DSLUG_VERSION='"dev"' src/slug.c try.c -o try && ./try
```

- [ ] no sanitizer reports

<details class="hint">
<summary>Hint 1 — a trap you may hit</summary>

`printf("%d %s", slug_slugify_with(text, &o, &out), out)` prints a stale `out`.
C doesn't specify the order in which function arguments are evaluated. Call
first, print after.

</details>

## Check your work

<div class="checkpoint">

```sh
git add -A && git commit -m "Implement slug_slugify for ASCII text"
shipwright-verify c 3
```

The checker builds a small program against *your* library and runs every ASCII
case from the [spec vectors](../spec/slug.md#test-vectors) through it.

</div>

## Going further

- Read about [opaque types](https://en.wikipedia.org/wiki/Opaque_data_type): with
  `typedef struct slug_options slug_options;` and constructor/setter functions,
  you could add fields without breaking binary compatibility. Stage 10 explains
  why that matters for shared libraries.

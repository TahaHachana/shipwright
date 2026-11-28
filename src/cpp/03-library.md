# Stage 3 — The library

<div class="stage-goal">

**Goal:** an idiomatic C++20 API implementing the [`slug` spec](../spec/slug.md) for
ASCII text: value types, no manual memory management, validation that can't be
bypassed, and errors as exceptions.

**Why it matters:** C++ users expect APIs that are hard to misuse: no raw
pointers to free, no output parameters, no states that can be invalid. Compare
with [the C API](../c/03-library.md): same algorithm, very different contract.

</div>

Transliteration comes in stage 5. For now, treat every non-ASCII byte like
punctuation.

## Task 3.1 — Design the API

The checker and your users rely on this API:

```cpp
namespace slug {

class InvalidSeparator : public std::invalid_argument {
public:
    explicit InvalidSeparator(char separator);
    char separator() const noexcept;
};

class Options {
public:
    Options &separator(char separator);          // throws InvalidSeparator
    Options &max_len(std::size_t max_len) noexcept;
    Options &keep_case(bool keep_case = true) noexcept;

    char separator() const noexcept;
    std::optional<std::size_t> max_len() const noexcept;
    bool keep_case() const noexcept;
};

std::string slugify(std::string_view text, const Options &options = {});

} // namespace slug
```

```cpp
slug::slugify("one two three", slug::Options{}.separator('_').max_len(9)); // "one_two"
```

- [ ] an `Options` with an invalid separator can't exist
- [ ] the API never hands out memory to free

<details class="hint">
<summary>Hint 1 — the design choices</summary>

- **`std::string_view` in**: works with `std::string`, literals and slices without
  copying, and isn't a C string, so embedded NUL bytes are fine.
- **`std::string` out**: the caller owns the result, automatically.
- **Setters that validate and return `*this`**: they chain, and a failing
  setter throws *before* changing anything.
- **`std::optional<std::size_t>`** says "maybe a limit" without a sentinel value.
- **An exception type derived from `std::invalid_argument`**: callers can catch it
  precisely, or generically.
- **`[[nodiscard]]`** on `slugify`: ignoring the result is always a bug.

</details>

<details class="hint">
<summary>Hint 2 — std::expected?</summary>

C++23's `std::expected<Options, Error>` is an alternative to exceptions, like
Rust's `Result`. But GCC 12, our oldest compiler, doesn't ship it. Toolchain
constraints shape APIs.

</details>

## Task 3.2 — Internals in a detail namespace

Put the truncation helper in `src/slug_internal.hpp`, in `namespace slug::detail`,
so tests can reach it and users never see it.

## Task 3.3 — Implement it

Implement the algorithm with ASCII helpers of your own (not `std::isalnum`, which
is locale-dependent and undefined for negative `char`), and give
`InvalidSeparator` a readable message, even for unprintable bytes.

- [ ] `slug::slugify("  --Hello, World!--  ")` is `"hello-world"`
- [ ] a throwaway `main` built with `-fsanitize=address,undefined` runs cleanly

<details class="hint">
<summary>Hint 1 — a nice difference from C</summary>

`std::string_view{"!\"#..."}.find(c)` doesn't find `'\0'`: a `string_view` of a
literal excludes the terminator. The special case the C track needed disappears.

</details>

<details class="solution">
<summary>Solution</summary>

`include/slug/slug.hpp`:

```cpp
{{#include ../../solutions/cpp/03-library/include/slug/slug.hpp}}
```

`src/slug.cpp`:

```cpp
{{#include ../../solutions/cpp/03-library/src/slug.cpp}}
```

</details>

## Check your work

<div class="checkpoint">

```sh
git add -A && git commit -m "Implement slugify for ASCII text"
shipwright-verify cpp 3
```

</div>

## Going further

- Should `slugify` be `noexcept`? (It can throw `std::bad_alloc`. What do most
  standard library functions do?)
- Read the C++ Core Guidelines on [interfaces](https://isocpp.github.io/CppCoreGuidelines/CppCoreGuidelines#S-interfaces).

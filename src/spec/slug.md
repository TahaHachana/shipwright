# The `slug` specification

Every track builds the same project. This page is the single source of truth for
what it does. When a track and this page disagree, this page wins (and please
[open an issue](https://github.com/TahaHachana/shipwright/issues)).

The project has two parts:

- a **library** exposing a `slugify` function and an options type, and
- a **command-line tool** named `slug`, built on the library.

## The algorithm

Given an input string and options, produce the slug:

1. **Transliterate** the input to ASCII: `é` → `e`, `ß` → `ss`, `Æ` → `AE`,
   `Ł` → `L`. A character with no transliteration acts like punctuation (step 3).
   Use an existing library for this; every ecosystem has one.
   *Tracks add this step in their "Using libraries" stage. Until then, treat every
   non-ASCII character like punctuation.*
2. **Lowercase** ASCII letters, unless `keep_case` is set.
3. **Split into words.** A word is a maximal run of ASCII letters and digits
   (`[A-Za-z0-9]+`). Everything else (spaces, punctuation, symbols, underscores,
   leftovers from step 1) only separates words.
4. **Join** the words with the separator. No separator is ever placed at the start
   or the end, and never two in a row.
5. **Truncate** if `max_len` is set and the slug is longer than `max_len`
   characters:
   - cut at the last separator that keeps the slug within `max_len`, so whole words
     are kept;
   - if even the first word is longer than `max_len`, cut that word to exactly
     `max_len` characters;
   - the result never ends with a separator. `max_len = 0` gives an empty slug.

The output only ever contains ASCII letters, digits and the separator.

## Options

| Option      | Type                 | Default | Meaning |
|-------------|----------------------|---------|---------|
| `separator` | one character        | `-`     | Placed between words. Must be **ASCII punctuation** (`` !"#$%&'()*+,-./:;<=>?@[\]^_`{\|}~ ``). Anything else — a letter, digit, space or non-ASCII character — is an **error**. |
| `max_len`   | non-negative integer | none    | Maximum length of the slug in characters (see step 5). |
| `keep_case` | boolean              | `false` | Skip step 2. |

The library reports an invalid separator with the language's normal error mechanism
(a `Result`, an exception, an error return value…). It never silently replaces it.

## Library API

Names follow each language's conventions, but every track provides:

- `slugify(text)`: slug with the default options.
- `slugify_with(text, options)` (or an optional parameter, or keyword arguments):
  slug with custom options.
- An options value with a way to set each option, rejecting invalid separators.

## Command-line interface

```text
slug [OPTIONS] [TEXT]...

Arguments:
  [TEXT]...          Text to slugify. Several arguments are joined with a space.
                     Without any, each line of standard input is slugified and
                     printed on its own line.

Options:
  -s, --sep <CHAR>   Separator (default: -)
  -m, --max <N>      Maximum length
  -k, --keep-case    Keep the original letter case
  -h, --help         Print help
  -V, --version      Print the version
```

**Exit codes:** `0` on success; `2` for invalid usage (unknown flag, invalid
separator, non-numeric `--max`), with a message on standard error; `1` for any
other failure, such as an I/O error.

```console
$ slug "Hello, World!"
hello-world
$ slug --sep _ --max 9 One Two Three
one_two
$ printf 'Crème Brûlée\nDon'"'"'t Panic\n' | slug
creme-brulee
don-t-panic
$ slug --sep x foo
error: invalid value 'x' for '--sep <CHAR>': ...
$ echo $?
2
```

The last stage of each track adds one feature, following the normal maintenance
process: the `SLUG_SEP` and `SLUG_MAX` environment variables provide defaults for
`--sep` and `--max`, and command-line flags take precedence.

## Test vectors

[`vectors.json`](vectors.json) holds the expected results, shared by all tracks.
Copy it into your project's tests unchanged. `shipwright-verify` also runs it
against your library.

```sh
curl -fsSLO https://raw.githubusercontent.com/TahaHachana/shipwright/main/src/spec/vectors.json
```

Each case has a `name`, an `input`, optional `options` (`separator`, `max_len`,
`keep_case`), the `expected` slug, and `"unicode": true` when it needs
transliteration. `invalid_separators` lists separators that must be rejected.

<details class="solution">
<summary>Show vectors.json</summary>

```json
{{#include vectors.json}}
```

</details>

## Why these rules?

They are deliberately simple and unambiguous, so that eight implementations in
eight languages agree byte for byte. Real slug libraries make different choices
(dropping apostrophes so `don't` becomes `dont`, splitting `camelCase`, removing
stop words…). Feel free to explore those under "Going further", but keep the core
behaviour identical so the shared vectors keep passing.

# Stage 5 — Using libraries

<div class="stage-goal">

**Goal:** transliterate Unicode with anyascii, fetched **from source** at a pinned,
hash-verified release, compiled into your library without leaking into its
interface, and pass the **full** spec.

**Why it matters:** C has no `cargo add`. Every dependency is a decision about
*how* to get it (system package, vcpkg/Conan, vendored copy, fetched source),
and each choice affects everyone who builds your code, especially Linux
distributions.

</div>

## Task 5.1 — Choose how to get the dependency

anyascii has a [C implementation](https://github.com/anyascii/anyascii/tree/master/impl/c):
one `.c` file (a 1.3 MB table) and one header, ISC-licensed. Your options:

| Approach | Pros | Cons |
|----------|------|------|
| **System package** + `find_package`/`pkg-config` | what distributions want | anyascii isn't packaged anywhere |
| **vcpkg / Conan** | versioned, cross-platform | there's no port; users need the tool |
| **Vendoring** (copy into `third_party/`) | offline, simple | updates are manual; easy to modify by accident |
| **FetchContent** from a release URL + hash | pinned, verified, no copy in git | needs network at configure time (fixable, stage 10) |

- [ ] you can say why the reference solution uses FetchContent here

## Task 5.2 — Fetch it, pinned and verified

Use `FetchContent` to download the `0.3.3` release tarball, with its SHA-256
in `URL_HASH`. A changed or corrupted download must fail the build.

- [ ] deleting `build/` and configuring again downloads and verifies anyascii

<details class="hint">
<summary>Hint 1 — the hash</summary>

```sh
curl -fsSL -o anyascii.tar.gz https://github.com/anyascii/anyascii/archive/refs/tags/0.3.3.tar.gz
sha256sum anyascii.tar.gz
```

</details>

<details class="hint">
<summary>Hint 2 — don't run upstream's CMakeLists.txt</summary>

`FetchContent_MakeAvailable` normally `add_subdirectory()`s the download.
anyascii's `impl/c/CMakeLists.txt` also builds a program and a test, and it
declares `cmake_minimum_required(VERSION 2.8.12.2)`, which **CMake 4
rejects**. Set `SOURCE_SUBDIR` to a directory that doesn't exist: CMake then
only downloads, and you compile `anyascii.c` yourself.

</details>

## Task 5.3 — Keep third-party code at arm's length

Compile `anyascii.c` as its own `OBJECT` library and link it into `slug`. Your
warning flags (stage 7) must not apply to it, and it must not become part of
your library's public interface.

- [ ] `libslug` contains anyascii's code, and needs nothing else to link

<details class="hint">
<summary>Hint 1</summary>

Build once with `-DCMAKE_C_FLAGS="-Wall -Wextra -Wpedantic"`: anyascii's 55 000
character string literals trip `-Woverlength-strings`. Warnings belong on *your*
targets only. Link the object library with
`target_link_libraries(slug PRIVATE $<BUILD_INTERFACE:slug_anyascii>)`: its
objects go into libslug, and the `BUILD_INTERFACE` keeps it out of the exported
interface in stage 10.

</details>

## Task 5.4 — Decode UTF-8, transliterate

anyascii's API works on **one code point at a time**:
`size_t anyascii(uint_least32_t codepoint, const char **ascii)`. So decode the
UTF-8 input yourself, call anyascii for each non-ASCII code point, and feed the
resulting characters into the existing word loop. Remove the Unicode skip from
the tests.

- [ ] all spec vectors pass, Unicode ones included
- [ ] malformed UTF-8 (a lone `0x80`, a truncated sequence, an overlong `/`) is treated like punctuation
- [ ] output longer than the input works: an emoji becomes `grinning`

<details class="hint">
<summary>Hint 1 — the buffer must grow now</summary>

Transliteration can make text *longer* (4 bytes of 😀 become 10 characters).
Replace the fixed `malloc` with a small growable buffer (`data`, `len`, `cap`,
doubling with `realloc`), and free it on every error path.

</details>

<details class="hint">
<summary>Hint 2 — a safe decoder</summary>

Lead byte `0xC2–0xDF` starts 2 bytes, `0xE0–0xEF` 3, `0xF0–0xF4` 4. Every
continuation byte matches `10xxxxxx`, which also stops you at the terminating NUL.
Reject overlong forms, surrogates (`U+D800–DFFF`) and anything above `U+10FFFF`.
On any error, return `U+FFFD` and advance **one** byte, so you always make
progress.

</details>

<details class="solution">
<summary>Solution</summary>

`CMakeLists.txt`:

```cmake
{{#include ../../solutions/c/05-dependencies/CMakeLists.txt}}
```

`src/slug.c`:

```c
{{#include ../../solutions/c/05-dependencies/src/slug.c}}
```

```sh
cmake -S . -B build && cmake --build build && ctest --test-dir build
git add -A && git commit -m "Transliterate non-ASCII text with anyascii" \
  -m "Fetched from source at 0.3.3, verified by SHA-256, ISC-licensed."
```

Credit anyascii in your README: the ISC license requires its notice to travel
with the code.

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify c 5
```

</div>

## Going further

- Try vcpkg in manifest mode with a dependency that *is* packaged, for example
  a test framework: a `vcpkg.json`, and `-DCMAKE_TOOLCHAIN_FILE=$VCPKG_ROOT/scripts/buildsystems/vcpkg.cmake`.
- `FETCHCONTENT_TRY_FIND_PACKAGE_MODE` lets FetchContent prefer an installed
  copy when one exists.

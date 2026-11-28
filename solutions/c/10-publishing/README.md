# slug

[![CI](https://github.com/your-user/slug/actions/workflows/ci.yml/badge.svg)](https://github.com/your-user/slug/actions/workflows/ci.yml)

Turn any text into a clean, URL-friendly slug — as a C library or a command-line tool.

```text
"Crème Brûlée: a recipe!"  ->  creme-brulee-a-recipe
```

## Build and install

You need a C11 compiler (GCC, Clang or MSVC) and CMake 3.25 or later. The
build downloads one dependency, [anyascii](https://github.com/anyascii/anyascii)
(ISC license), checking its SHA-256, and compiles it into libslug.

```sh
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release   # add -DBUILD_SHARED_LIBS=ON for a shared library
cmake --build build
ctest --test-dir build
cmake --install build --prefix ~/.local
```

This installs the `slug` program and its manual page, the library and header,
a CMake package and a pkg-config file.

### Packaging slug

To build without network access (as Linux distributions do), provide
anyascii's sources yourself:

```sh
cmake -S . -B build -DFETCHCONTENT_FULLY_DISCONNECTED=ON \
      -DFETCHCONTENT_SOURCE_DIR_ANYASCII=/path/to/anyascii-0.3.3
```

## Use the CLI

```console
$ slug "Hello, World!"
hello-world
$ slug --sep _ --max 9 "one two three"
one_two
$ printf 'First post\nSecond post\n' | slug
first-post
second-post
```

Run `slug --help`, or read the manual page: `man slug`.

## Use the library

With CMake, after installing:

```cmake
find_package(slug 0.1 REQUIRED)
target_link_libraries(your_program PRIVATE slug::slug)
```

Or embed it from source, pinned to a release:

```cmake
include(FetchContent)
FetchContent_Declare(slug GIT_REPOSITORY https://github.com/your-user/slug GIT_TAG v0.1.0)
FetchContent_MakeAvailable(slug)
target_link_libraries(your_program PRIVATE slug::slug)
```

Without CMake: `cc main.c $(pkg-config --cflags --libs slug)`.

```c
#include <stdio.h>
#include <slug/slug.h>

int main(void) {
    char *s = slug_slugify("Crème Brûlée");
    if (s != NULL) {
        puts(s); /* creme-brulee */
        slug_free(s);
    }

    slug_options options = slug_options_default();
    options.separator = '_';
    options.max_len = 9;
    char *t = NULL;
    slug_status status = slug_slugify_with("one two three", &options, &t);
    if (status == SLUG_OK) {
        puts(t); /* one_two */
        slug_free(t);
    } else {
        fprintf(stderr, "%s\n", slug_status_message(status));
    }
    return 0;
}
```

Every string the library returns is yours: free it with `slug_free()`. The full
API is documented in [`include/slug/slug.h`](include/slug/slug.h).

## Supported platforms

Linux, macOS and Windows, with GCC, Clang or MSVC. The library is plain C11.

## Contributing

Contributions are welcome! Please read [CONTRIBUTING.md](CONTRIBUTING.md) first.
Everyone taking part is expected to follow the [Code of Conduct](CODE_OF_CONDUCT.md).
To report a security problem, see [SECURITY.md](SECURITY.md).

## License

[MIT](LICENSE). The bundled transliteration table comes from anyascii, under
the ISC license.

# slug

[![CI](https://github.com/your-user/slug/actions/workflows/ci.yml/badge.svg)](https://github.com/your-user/slug/actions/workflows/ci.yml)

Turn any text into a clean, URL-friendly slug — as a C++ library or a command-line tool.

```text
"Crème Brûlée: a recipe!"  ->  creme-brulee-a-recipe
```

## Build

You need a C++20 compiler (GCC 12+, Clang 14+ or MSVC 2022), CMake 3.25+ and
[vcpkg](https://vcpkg.io), which provides the dependencies listed in
[`vcpkg.json`](vcpkg.json): Catch2, CLI11, and
[anyascii](https://github.com/anyascii/anyascii) (ISC license) through the
overlay port in [`ports/`](ports/).

```sh
export VCPKG_ROOT=/path/to/vcpkg
cmake --workflow --preset dev      # configure, build, test
./build/dev/slug "Hello, World!"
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

Run `slug --help`, or read the manual page: `man ./docs/slug.1`.

## Use the library

With vcpkg, add `slug` to your `vcpkg.json` (see [`ports/slug`](ports/slug) until
it's in the registry), then:

```cmake
find_package(slug 0.1 CONFIG REQUIRED)
target_link_libraries(your_program PRIVATE slug::slug)
```

Or build and install it yourself: `cmake --preset release && cmake --build --preset release && cmake --install build/release --prefix <dir>`.

```cpp
#include <iostream>
#include <slug/slug.hpp>

int main() {
    std::cout << slug::slugify("Crème Brûlée") << '\n'; // creme-brulee

    const auto options = slug::Options{}.separator('_').max_len(9);
    std::cout << slug::slugify("one two three", options) << '\n'; // one_two

    try {
        slug::Options{}.separator('x');
    } catch (const slug::InvalidSeparator &error) {
        std::cerr << error.what() << '\n';
    }
}
```

`slugify` takes any `std::string_view` and returns a `std::string`. It never
throws except `std::bad_alloc`; only `Options::separator()` validates and
throws. The API is documented in [`include/slug/slug.hpp`](include/slug/slug.hpp).

## Supported platforms

Linux, macOS and Windows, with GCC, Clang or MSVC, in C++20.

## Contributing

Contributions are welcome! Please read [CONTRIBUTING.md](CONTRIBUTING.md) first.
Everyone taking part is expected to follow the [Code of Conduct](CODE_OF_CONDUCT.md).
To report a security problem, see [SECURITY.md](SECURITY.md).

## License

[MIT](LICENSE). Transliteration uses anyascii, under the ISC license.

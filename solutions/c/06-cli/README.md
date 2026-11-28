# slug

Turn any text into a clean, URL-friendly slug.

```text
"Hello, World!"  ->  hello-world
```

This repository is a CMake project with:

- `include/slug/slug.h` — the library's public header
- `src/` — the library
- `cli/` — the `slug` command-line tool

## Build

```sh
cmake -S . -B build
cmake --build build
./build/slug
```

## Dependencies

[anyascii](https://github.com/anyascii/anyascii) (ISC license) for
transliteration. The build downloads release 0.3.3 and checks its SHA-256.

## License

[MIT](LICENSE). The transliteration table comes from anyascii, under the ISC
license.

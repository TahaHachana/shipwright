# slug

Turn any text into a clean, URL-friendly slug.

```text
"Hello, World!"  ->  hello-world
```

This repository is a CMake project with:

- `include/slug/slug.hpp` — the library's public header
- `src/` — the library
- `cli/` — the `slug` command-line tool

## Build

```sh
cmake -S . -B build
cmake --build build
./build/slug
```

## License

[MIT](LICENSE)

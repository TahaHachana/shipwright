# Shipwright

Building and shipping an open source project, end to end — a hands-on book.

Shipwright teaches the parts of open source that language tutorials skip:
isolated dev environments, repository layout, licensing, unit and integration
tests, dependencies from registries and from source, CI, packaging, publishing,
tagged releases with binaries, and maintenance. Every track builds the same small
project, `slug`, a library and CLI that turns text into URL-friendly slugs, as a
series of CodeCrafters-style stages with hints, tested solutions and a
`shipwright-verify` checker.

| Track | Status |
|-------|--------|
| Rust | complete |
| Go | complete |
| Python | complete |
| F# | complete |
| C | complete |
| C++ | complete |
| Haskell | complete |
| V | planned |

## Read it

- Online: <https://tahahachana.github.io/shipwright/>
- Locally: `cargo install mdbook && mdbook serve --open`

## Repository layout

- `src/` — the book, including the shared [`slug` spec](src/spec/slug.md) and its test vectors
- `solutions/` — a complete, CI-tested project snapshot for every stage of every track
- `verify/` — the `shipwright-verify` checker readers run against their own projects

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

MIT, see [LICENSE](LICENSE).

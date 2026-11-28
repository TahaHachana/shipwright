# slug

[![CI](https://github.com/YOUR-USER/slug/actions/workflows/ci.yml/badge.svg)](https://github.com/YOUR-USER/slug/actions/workflows/ci.yml)

Turn any text into a clean, URL-friendly slug — as a Rust library or a command-line tool.

```text
"Crème Brûlée: a recipe!"  ->  creme-brulee-a-recipe
```

## Install the CLI

```sh
cargo install --git https://github.com/YOUR-USER/slug slug-cli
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

Run `slug --help` for every option.

## Use the library

Add it to your project:

```toml
[dependencies]
slug = { git = "https://github.com/YOUR-USER/slug" }
```

```rust
use slug::{Options, slugify, slugify_with};

fn main() -> Result<(), slug::InvalidSeparator> {
    assert_eq!(slugify("Crème Brûlée"), "creme-brulee");

    let options = Options::new().separator('_')?.max_len(9);
    assert_eq!(slugify_with("one two three", &options), "one_two");
    Ok(())
}
```

Full API documentation: run `cargo doc --open`.

## Minimum supported Rust version

Rust 1.85 or newer. Raising it is not considered a breaking change, but it is
always called out in the [changelog](CHANGELOG.md).

## Contributing

Contributions are welcome! Please read [CONTRIBUTING.md](CONTRIBUTING.md) first.
Everyone taking part is expected to follow the [Code of Conduct](CODE_OF_CONDUCT.md).
To report a security problem, see [SECURITY.md](SECURITY.md).

## License

Licensed under either of

- Apache License, Version 2.0 ([LICENSE-APACHE](LICENSE-APACHE))
- MIT license ([LICENSE-MIT](LICENSE-MIT))

at your option.

Unless you explicitly state otherwise, any contribution intentionally submitted
for inclusion in the work by you, as defined in the Apache-2.0 license, shall be
dual licensed as above, without any additional terms or conditions.

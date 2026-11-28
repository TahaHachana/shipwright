# yourhandle-slug

Turn any text into a clean, URL-friendly slug.

```rust
use slug::{Options, slugify, slugify_with};

fn main() -> Result<(), slug::InvalidSeparator> {
    assert_eq!(slugify("Crème Brûlée"), "creme-brulee");

    let options = Options::new().separator('_')?.max_len(9);
    assert_eq!(slugify_with("one two three", &options), "one_two");
    Ok(())
}
```

Looking for the command-line tool? See
[`yourhandle-slug-cli`](https://crates.io/crates/yourhandle-slug-cli).

Licensed under either of MIT or Apache-2.0, at your option.

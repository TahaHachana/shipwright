# yourhandle-slug-cli

The `slug` command: turn any text into a clean, URL-friendly slug.

```console
$ cargo install yourhandle-slug-cli
$ slug "Hello, World!"
hello-world
$ printf 'First post\nSecond post\n' | slug --sep _
first_post
second_post
```

Run `slug --help` for every option. The library behind it is
[`yourhandle-slug`](https://crates.io/crates/yourhandle-slug).

Licensed under either of MIT or Apache-2.0, at your option.

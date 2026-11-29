# slug

Turn any text into a clean, URL-friendly slug.

```text
"Hello, World!"  ->  hello-world
```

This repository is one cabal package with two components:

- `src/` — the library, module `Text.Slug`
- `app/` — the `slug` command-line tool, built on the library
- `slug.cabal` — package metadata, components and dependencies
- `cabal.project` — project settings, such as the pinned compiler

## License

[BSD-3-Clause](LICENSE)

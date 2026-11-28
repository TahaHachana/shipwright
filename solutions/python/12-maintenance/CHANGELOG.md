# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.2.0] - 2026-12-05

### Added

- CLI: the `SLUG_SEP` and `SLUG_MAX` environment variables set defaults for
  `--sep` and `--max`. Options on the command line still win.

## [0.1.0] - 2026-11-28

### Added

- `slugify` turns text into URL-friendly slugs, with `separator`, `max_len`
  and `keep_case` options.
- `InvalidSeparatorError` for separators that are not ASCII punctuation.
- Transliteration of non-ASCII letters (`Crème` → `creme`).
- The `slug` command-line tool (also `python -m slug`), reading arguments or
  standard input.
- Type hints for the whole package (`py.typed`).
- Published on PyPI as `yourhandle-slug`; the import name is still `slug`.

[Unreleased]: https://github.com/your-user/slug/compare/v0.2.0...HEAD
[0.2.0]: https://github.com/your-user/slug/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/your-user/slug/releases/tag/v0.1.0

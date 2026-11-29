# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to the [Haskell Package Versioning Policy](https://pvp.haskell.org).

## [Unreleased]

## [0.1.1.0] - 2026-12-05

### Added

- CLI: the `SLUG_SEP` and `SLUG_MAX` environment variables set defaults for
  `--sep` and `--max`. Options on the command line still win.

The library's API is unchanged.

## [0.1.0.0] - 2026-11-29

### Added

- `Text.Slug.slugify` and `slugifyWith` turn text into URL-friendly slugs,
  with `Options` for the separator, a maximum length and case.
- `mkSeparator` checks that a separator is ASCII punctuation, and returns an
  `InvalidSeparator` otherwise.
- Transliteration of non-ASCII letters (`Crème` → `creme`) with unidecode.
- The `slug` command-line tool, reading arguments or standard input.

[Unreleased]: https://github.com/your-user/slug/compare/v0.1.1.0...HEAD
[0.1.1.0]: https://github.com/your-user/slug/compare/v0.1.0.0...v0.1.1.0
[0.1.0.0]: https://github.com/your-user/slug/releases/tag/v0.1.0.0

# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.2.0] - 2026-12-05

### Added

- CLI: the `SLUG_SEP` and `SLUG_MAX` environment variables set defaults for
  `--sep` and `--max`. Flags still win.

### Changed

- The library version moves to 0.2.0 together with the CLI; its API is unchanged.

## [0.1.0] - 2026-11-28

### Added

- `slugify` and `slugify_with` turn text into URL-friendly slugs.
- `Options` to set the separator, a maximum length and case preservation.
- Transliteration of non-ASCII letters (`Crème` → `creme`).
- The `slug` command-line tool, reading arguments or standard input.

[Unreleased]: https://github.com/YOUR-USER/slug/compare/v0.2.0...HEAD
[0.2.0]: https://github.com/YOUR-USER/slug/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/YOUR-USER/slug/releases/tag/v0.1.0

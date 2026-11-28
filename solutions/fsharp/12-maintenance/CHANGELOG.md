# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.2.0] - 2026-12-05

### Added

- CLI: the `SLUG_SEP` and `SLUG_MAX` environment variables set defaults for
  `--sep` and `--max`. Options on the command line still win.

### Changed

- The library version moves to 0.2.0 together with the CLI; its API is unchanged.

## [0.1.0] - 2026-11-28

### Added

- `Slug.slugify` and `Slug.slugifyWith` turn text into URL-friendly slugs
  (`Slug.Slugify` / `Slug.SlugifyWith` from C#).
- `Slug.Options` with `withSeparator`, `withMaxLength` and `withKeepCase`;
  invalid options are reported as `SlugError` values.
- Transliteration of non-ASCII letters (`Crème` → `creme`).
- The `slug` command-line tool, reading arguments or standard input,
  installable with `dotnet tool install -g YourHandle.Slug.Cli`.

[Unreleased]: https://github.com/your-user/slug/compare/v0.2.0...HEAD
[0.2.0]: https://github.com/your-user/slug/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/your-user/slug/releases/tag/v0.1.0

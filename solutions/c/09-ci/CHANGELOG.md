# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- `slug_slugify` and `slug_slugify_with` turn UTF-8 text into URL-friendly
  slugs, with `slug_options` for the separator, a maximum length and case.
- Transliteration of non-ASCII letters (`Crème` → `creme`) with anyascii.
- The `slug` command-line tool, reading arguments or standard input, and its
  manual page.

[Unreleased]: https://github.com/your-user/slug/commits/main

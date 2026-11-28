# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- `slug::slugify` turns UTF-8 text into URL-friendly slugs, with
  `slug::Options` for the separator, a maximum length and case.
- `slug::InvalidSeparator` (a `std::invalid_argument`) for separators that are
  not ASCII punctuation.
- Transliteration of non-ASCII letters (`Crème` → `creme`) with anyascii.
- The `slug` command-line tool, reading arguments or standard input, and its
  manual page.
- Installation with `cmake --install`: a CMake package (`find_package(slug)`,
  target `slug::slug`), an optional shared library (`-DBUILD_SHARED_LIBS=ON`,
  ABI version 0.1), and a vcpkg port in `ports/slug`.

[Unreleased]: https://github.com/your-user/slug/commits/main

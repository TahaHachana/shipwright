# Go track (coming soon)

This track is planned but not written yet. It will build the same
[`slug` project](../spec/slug.md) as every other track, through the same twelve
stages, the Go way.

| # | Stage | What it will cover in Go |
|---|-------|------------------------------|
| 1 | Isolated environment | dev container; the `go` and `toolchain` lines in `go.mod` |
| 2 | Repository & layout | `go mod init github.com/you/slug`, a package at the root, `cmd/slug/` for the CLI |
| 3 | Library | exported identifiers, functional options or an `Options` struct, `error` values |
| 4 | Unit tests | `go test`, table-driven tests, `testdata/`, `Example` functions as doc tests |
| 5 | Using libraries | modules, `go.sum`, the module proxy, `replace` directives, `govulncheck` |
| 6 | CLI & integration tests | the `flag` package, `os.Exit` codes, testing a binary with `os/exec` or `testscript` |
| 7 | Code quality | `gofmt`, `go vet`, [golangci-lint](https://golangci-lint.run) |
| 8 | Docs & community | doc comments and [pkg.go.dev](https://pkg.go.dev), the usual community files |
| 9 | CI | `actions/setup-go` with `go-version-file: go.mod`, matrix |
| 10 | Packaging | there is no upload step: a pushed tag *is* the release on the module proxy |
| 11 | Release | SemVer tags, major versions in the import path (`/v2`), [GoReleaser](https://goreleaser.com) |
| 12 | Maintenance | Dependabot for `gomod`, deprecation comments, retracting versions |

Until then, the [Rust track](../rust/index.md) shows the complete format, and the
[ecosystem cheat sheet](../appendix/ecosystem-matrix.md) compares the tools.

**Want to help write it?** See [Contributing a track](../appendix/contributing.md).

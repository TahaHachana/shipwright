# Go track

In this track you build `slug` in Go and ship it: a package anyone can
`go get`, documented on [pkg.go.dev](https://pkg.go.dev), a CLI installable with
`go install` or as prebuilt binaries from GitHub Releases, CI on three operating
systems, and a maintenance routine.

If you did the [Rust track](../rust/index.md) first, watch for the differences:
Go has no package registry to upload to, no separate dev-dependencies, and
versions live in git tags rather than in a manifest.

## Before you start

You should be comfortable with basic Go: packages, structs and methods,
interfaces, `error` values, slices and maps. If not,
[A Tour of Go](https://go.dev/tour/) is enough.

You need git, a GitHub account, and either a container engine with the dev
container CLI (see [the background chapter](../common/devcontainers.md)) or any
recent Go from [go.dev/dl](https://go.dev/dl/).

## The ecosystem at a glance

| Concern | Go tool |
|---------|---------|
| Toolchain pin | the `go` and `toolchain` lines in `go.mod`; `GOTOOLCHAIN` |
| Build tool & dependency manager | the `go` command |
| Manifest / checksums | `go.mod` / `go.sum` |
| Formatter / linters | `gofmt` / `go vet`, [golangci-lint](https://golangci-lint.run) |
| Test framework | built in: `go test`, `_test.go` files, `Example` functions |
| API docs | doc comments, `go doc`, [pkg.go.dev](https://pkg.go.dev) |
| "Registry" | none: the [module proxy](https://proxy.golang.org) serves tagged versions straight from your repository |
| Vulnerability check | [`govulncheck`](https://go.dev/doc/tutorial/govulncheck) |
| Release tooling | [GoReleaser](https://goreleaser.com) |

## Stages

| # | Stage | You will learn |
|---|-------|----------------|
| 1 | [Isolated dev environment](01-dev-environment.md) | dev containers, `go.mod`'s `go` and `toolchain` lines |
| 2 | [Git repository & project layout](02-project-init.md) | module paths, package at the root, `cmd/` for commands |
| 3 | [The library](03-library.md) | functional options, error types, doc comments |
| 4 | [Tests](04-unit-tests.md) | internal and external tests, table-driven tests, `testdata/`, examples |
| 5 | [Using libraries](05-dependencies.md) | `go get`, `go.sum`, `go mod tidy`, `replace`, `govulncheck` |
| 6 | [The CLI & integration tests](06-cli.md) | the `flag` package, testable `run`, exit codes, testing the binary |
| 7 | [Code quality](07-code-quality.md) | gofmt, go vet, golangci-lint, minimum Go version, git hooks |
| 8 | [Documentation & community files](08-docs.md) | README, CHANGELOG, CONTRIBUTING, SECURITY |
| 9 | [Continuous integration](09-ci.md) | GitHub Actions, `setup-go`, race detector, oldest-Go job |
| 10 | [Publishing on the module proxy](10-publishing.md) | tags as releases, pre-releases, pseudo-versions, version stamping |
| 11 | [Releasing](11-release.md) | SemVer tags, GoReleaser, binaries & checksums |
| 12 | [Maintenance](12-maintenance.md) | Dependabot, templates, the issue → PR → release loop, `/v2` |

The reference solution for each stage is in
[`solutions/go/`](https://github.com/TahaHachana/shipwright/tree/main/solutions/go).
Compare snapshots with `diff -r` to see exactly what a stage changes.

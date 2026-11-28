# V track (coming soon)

This track is planned but not written yet. It will build the same
[`slug` project](../spec/slug.md) as every other track, through the same twelve
stages, the V way.

| # | Stage | What it will cover in V |
|---|-------|------------------------------|
| 1 | Isolated environment | dev container building V from a pinned commit or release |
| 2 | Repository & layout | `v init`, `v.mod`, module layout, a `cmd/` program |
| 3 | Library | public functions and structs, `!` result types, option structs with defaults |
| 4 | Unit tests | `_test.v` files and `v test`, `assert` |
| 5 | Using libraries | [VPM](https://vpm.vlang.io), dependencies from git; no transliteration module exists yet, so you write a small table yourself |
| 6 | CLI & integration tests | the `flag` module, exit codes, running the binary from tests |
| 7 | Code quality | `v fmt`, `v vet`, `-prod` builds |
| 8 | Docs & community | `v doc`, the usual community files |
| 9 | CI | GitHub Actions with `vlang/setup-v` |
| 10 | Packaging | publishing a module on VPM |
| 11 | Release | tags, binaries, checksums |
| 12 | Maintenance | tracking a fast-moving language, Dependabot for Actions |

Until then, the [Rust track](../rust/index.md) shows the complete format, and the
[ecosystem cheat sheet](../appendix/ecosystem-matrix.md) compares the tools.

**Want to help write it?** See [Contributing a track](../appendix/contributing.md).

# Stage 10 — Publishing on the module proxy

<div class="stage-goal">

**Goal:** your module ready for the Go ecosystem: path and license right, a
pre-release `v0.1.0-rc.1` served by the module proxy and listed on pkg.go.dev,
consumed from a separate project, and a CLI that reports the version it was built
from.

**Why it matters:** Go has no registry to upload to. **A pushed git tag *is* a
release.** The [module proxy](https://proxy.golang.org) fetches it from your
repository on first request and caches it **forever**. Since there's no upload
step to double-check, the checking has to happen before you push the tag.

</div>

## Task 10.1 — Ready for the proxy

Check the three things that decide whether `go get` and pkg.go.dev work:

- the **module path** equals the repository path (`github.com/YOUR-USER/slug`),
- a **LICENSE** pkg.go.dev recognizes (otherwise it hides your documentation),
- `go.mod` and `go.sum` are **tidy**: nothing missing, nothing extra.

- [ ] `go mod tidy -diff` prints nothing, and the module path matches `git remote get-url origin`

## Task 10.2 — Stamp the version into the CLI

`slug --version` prints whatever `version` was set to at build time, `dev` by
default. But people will install it with `go install …@v0.1.0`, without any
build flags. Make the CLI fall back to the version the `go` command recorded in
the binary.

- [ ] `go build -ldflags "-X main.version=v9.9.9" ./cmd/slug && ./slug --version` prints `v9.9.9`
- [ ] without `-ldflags`, it prints the module version (or `(devel)`)

<details class="hint">
<summary>Hint 1</summary>

[`runtime/debug.ReadBuildInfo`](https://pkg.go.dev/runtime/debug#ReadBuildInfo)
returns the build info, and `info.Main.Version` is the main module's version.
Make `version` default to `""` and use the build info when it's empty.

</details>

<details class="solution">
<summary>Solution</summary>

The changed part of `cmd/slug/main.go`:

```go
{{#include ../../solutions/go/10-publishing/cmd/slug/main.go:23:41}}
```

What the build info contains, from a real checkout:

| How it was built | `slug --version` |
|------------------|------------------|
| `go install github.com/you/slug/cmd/slug@v0.1.0` | `slug v0.1.0` |
| `go build` on the commit tagged `v0.1.0-rc.1` | `slug v0.1.0-rc.1` |
| …with uncommitted changes | `slug v0.1.0-rc.1+dirty` |
| …one commit after the tag | `slug v0.1.0-rc.1.0.20261128162927-2726f8908b07` |
| GoReleaser with `-X main.version=…` (stage 11) | the release version |

The `TestVersion` test now only checks for the `slug ` prefix: the exact value
depends on how the test binary was built.

</details>

## Task 10.3 — Publish a pre-release

Practise on a pre-release before the real thing: commit, tag `v0.1.0-rc.1`
(annotated), push the tag, and ask the proxy for it.

- [ ] `GOPROXY=https://proxy.golang.org go list -m github.com/YOUR-USER/slug@v0.1.0-rc.1` prints the version
- [ ] pkg.go.dev shows your package (use its "Request" button if it doesn't yet)

<details class="hint">
<summary>Hint 1 — why a pre-release?</summary>

The proxy and the [checksum database](https://sum.golang.org) remember a
version's contents forever. If you move a tag later, everyone gets a
**checksum mismatch** error. A broken `v0.1.0-rc.1` costs nothing, and you simply
tag `rc.2`. `go get …@latest` ignores pre-releases when a normal release exists,
so nobody gets one by accident.

</details>

<details class="solution">
<summary>Solution</summary>

```sh
git add -A && git commit -m "Report module version in slug --version"
git push
git tag -a v0.1.0-rc.1 -m "v0.1.0-rc.1"
git push origin v0.1.0-rc.1
GOPROXY=https://proxy.golang.org go list -m github.com/YOUR-USER/slug@v0.1.0-rc.1
```

Then open `https://pkg.go.dev/github.com/YOUR-USER/slug@v0.1.0-rc.1` and request it
if needed.

</details>

## Task 10.4 — Be your own first user

Outside your repository, create a module `blog-permalinks` that prints
slugified permalinks. Depend on your package three ways, one at a time:

1. from the proxy: `go get github.com/YOUR-USER/slug@v0.1.0-rc.1`,
2. from a commit on `main`: `go get github.com/YOUR-USER/slug@<hash>`,
3. from your local checkout with a `replace` directive.

Also install the CLI the way users will:
`go install github.com/YOUR-USER/slug/cmd/slug@v0.1.0-rc.1 && slug --version`.

- [ ] all three work, and the installed `slug --version` prints `v0.1.0-rc.1`

<details class="solution">
<summary>Solution</summary>

`go.mod`:

```text
{{#include ../../solutions/go/consumer/go.mod}}
```

`main.go`:

```go
{{#include ../../solutions/go/consumer/main.go}}
```

```console
$ go run .
/blog/hello-world
/blog/creme-brulee-a-recipe
/blog/go-1-27-is-here
```

</details>

## Check your work

<div class="checkpoint">

From your `slug` project:

```sh
shipwright-verify go 10
```

</div>

## Going further

- Published a broken version? You can't delete it, but you can **retract** it: add
  `retract v0.1.0-rc.1 // reason` to `go.mod` and release a new version. `go get`
  then skips it and `go list -m -u` warns users still on it.
- Private modules: `GOPRIVATE=github.com/your-company/*` makes the `go` command
  bypass the public proxy and checksum database.
- Read [Publishing a module](https://go.dev/doc/modules/publishing) and
  [Module version numbering](https://go.dev/doc/modules/version-numbers).

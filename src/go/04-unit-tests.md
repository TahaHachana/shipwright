# Stage 4 — Tests

<div class="stage-goal">

**Goal:** internal tests for unexported helpers, external tests that run the
shared spec vectors against the public API, and `Example` functions that double
as documentation.

**Why it matters:** tests are how you accept a stranger's pull request with
confidence. In Go, examples are tests that also appear on pkg.go.dev, so they
document your package and can't go stale.

</div>

`go test` finds tests in files ending in `_test.go`. Those files come in two
flavours:

| File declares | Sees | Good for |
|---------------|------|----------|
| `package slug` (internal test) | everything, exported or not | helpers like `truncate` |
| `package slug_test` (external test) | only the exported API, like a user | behaviour of the public API, examples |

## Task 4.1 — Internal, table-driven tests

Create `slug_internal_test.go` in `package slug` with tests for: the default
separator, accepted and rejected separators (use `errors.As` and `errors.Is`),
and `truncate` as a **table-driven test**: a slice of anonymous structs with
inputs and wanted output, then a loop.

- [ ] `go test ./...` runs them and they pass

<details class="hint">
<summary>Hint 1 — the table-driven pattern</summary>

```go
tests := []struct {
	slug   string
	maxLen int
	want   string
}{
	{"hello-world", 5, "hello"},
	// ...
}
for _, tt := range tests {
	if got := truncate(tt.slug, tt.maxLen, '-'); got != tt.want {
		t.Errorf("truncate(%q, %d) = %q, want %q", tt.slug, tt.maxLen, got, tt.want)
	}
}
```

`t.Errorf` reports and continues, so you see every failing row. `t.Fatalf` stops
the test. Go's convention for messages is `got … , want …`.

</details>

<details class="solution">
<summary>Solution</summary>

`slug_internal_test.go`:

```go
{{#include ../../solutions/go/04-unit-tests/slug_internal_test.go}}
```

`TestNonASCIILettersActAsSeparators` records *current* behaviour on purpose. It
will fail in stage 5, and you'll update it.

</details>

## Task 4.2 — The spec vectors, as external tests

Download the [spec vectors](../spec/slug.md#test-vectors) to
`testdata/vectors.json` (unchanged!). In `slug_test.go` (`package slug_test`):

- decode the file with `encoding/json`,
- run each case as a **subtest** named after it (`t.Run`), skipping cases with
  `"unicode": true` for now,
- check that every `invalid_separators` entry makes `New` fail.

- [ ] `go test -run TestSpecVectors -v` lists one subtest per case, the Unicode ones skipped

<details class="hint">
<summary>Hint 1 — testdata/</summary>

```sh
mkdir -p testdata
curl -fsSL -o testdata/vectors.json \
  https://raw.githubusercontent.com/TahaHachana/shipwright/main/src/spec/vectors.json
```

`go test` runs each package's tests *in that package's directory*, so
`os.ReadFile("testdata/vectors.json")` just works. The go tool ignores
directories named `testdata` when building, so they're the standard home for
fixtures.

</details>

<details class="hint">
<summary>Hint 2 — optional JSON fields</summary>

Use pointer fields (`*string`, `*int`) for options that may be absent, so you can
tell "missing" (`nil`) from "zero".

</details>

<details class="hint">
<summary>Hint 3 — no dev-dependencies in Go</summary>

`encoding/json` and `testing` are in the standard library, so this stage adds no
dependencies. Had you used a test library (say, `github.com/google/go-cmp`), it
would go into `go.mod` like any other dependency. Go has no separate
dev-dependency section. Users of your package download it but never compile it
unless they run your tests.

</details>

<details class="solution">
<summary>Solution</summary>

`slug_test.go`:

```go
{{#include ../../solutions/go/04-unit-tests/slug_test.go}}
```

Subtests give each case a name in the output (`TestSpecVectors/max_len_zero`),
and let you run just one: `go test -run 'TestSpecVectors/max_len_zero'`.

</details>

## Task 4.3 — Examples

Write `example_test.go` with an `ExampleMake` and an `ExampleNew`. Each ends with
an `// Output:` comment that `go test` checks.

- [ ] `go test -run Example -v` shows them passing
- [ ] `go doc` users and pkg.go.dev will see them next to `Make` and `New`

<details class="hint">
<summary>Hint 1 — naming</summary>

`ExampleMake` attaches to the function `Make`, `ExampleSlugifier_Make` to the
method, and `ExampleMake_unicode` is a second example for `Make` (suffix
starting with a lowercase letter). Without an `// Output:` comment, an example
is compiled but not run.

</details>

<details class="solution">
<summary>Solution</summary>

`example_test.go`:

```go
{{#include ../../solutions/go/04-unit-tests/example_test.go}}
```

```sh
go test ./...
git add -A && git commit -m "Add internal, external and example tests"
```

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify go 4
```

</div>

## Going further

- Coverage: `go test -coverprofile=c.out ./... && go tool cover -html=c.out`.
- Fuzzing is built in: write `func FuzzMake(f *testing.F)` asserting invariants
  (output only contains `[a-z0-9-]`, never starts or ends with `-`,
  `Make(Make(x)) == Make(x)`), then run `go test -fuzz FuzzMake`.
- `t.Parallel()` in subtests: when is it safe here?

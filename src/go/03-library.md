# Stage 3 — The library

<div class="stage-goal">

**Goal:** a documented package implementing the [`slug` spec](../spec/slug.md)
for ASCII text, with an idiomatic Go API that can't be misused.

**Why it matters:** once people import your package, every exported name is a
promise ([SemVer](../common/semver-and-changelogs.md)). Go's
[compatibility culture](https://go.dev/blog/module-compatibility) is strict:
design the API so that it can grow without breaking.

</div>

Work in `slug.go` at the module root. You can delete `doc.go` and move the
package comment into `slug.go`. Transliteration comes in stage 5. For now,
treat every non-ASCII character like punctuation, as the spec says.

## Task 3.1 — Design the API with functional options

The spec asks for "slugify with defaults", "slugify with options", and options
that reject invalid separators. In Go, the checker and your users rely on:

```go
func Make(text string) string                       // default options

type Slugifier struct{ /* unexported fields */ }
func New(opts ...Option) (*Slugifier, error)        // validates every option
func (s *Slugifier) Make(text string) string

type Option func(*Slugifier) error
func WithSeparator(sep rune) Option
func WithMaxLen(n int) Option
func WithKeepCase() Option
```

Usage:

```go
s, err := slug.New(slug.WithSeparator('_'), slug.WithMaxLen(20))
if err != nil { /* invalid option */ }
fmt.Println(s.Make("Hello big world"))
```

- [ ] `Slugifier` has no exported fields
- [ ] `New` returns an error for an invalid separator or a negative length

<details class="hint">
<summary>Hint 1 — why not `slug.Slugify` and an `Options` struct?</summary>

**Names:** callers write `slug.Make(…)`. `slug.Slugify` would repeat the package
name ("stutter"), which [Effective Go](https://go.dev/doc/effective_go#package-names)
asks you to avoid.

**Options:** a struct with exported fields can't enforce "the separator must be
punctuation", and its zero value is ambiguous here (does `MaxLen: 0` mean "no
limit" or "empty slug"?). *Functional options* validate in one place (`New`),
read well at the call site, and you can add more later without breaking anyone.

</details>

<details class="hint">
<summary>Hint 2 — implementing an option</summary>

An `Option` is a function that modifies the `Slugifier` being built:

```go
func WithMaxLen(n int) Option {
	return func(s *Slugifier) error {
		if n < 0 {
			return ErrNegativeMaxLen
		}
		s.maxLen = n
		return nil
	}
}
```

`New` starts from the defaults and applies each option in turn, returning the
first error.

</details>

## Task 3.2 — Errors callers can inspect

Callers should be able to tell *why* `New` failed without parsing strings:

- an invalid separator returns an `*InvalidSeparatorError` with the rejected rune
  in a field (check it with `errors.As`),
- a negative length returns a sentinel `ErrNegativeMaxLen` (check it with
  `errors.Is`).

- [ ] error messages start with `slug:` and name the bad value

<details class="hint">
<summary>Hint 1</summary>

A sentinel is a package-level `var ErrX = errors.New("…")`. A typed error is any
type with an `Error() string` method. Return it as a pointer, so that
`errors.As(err, &target)` with `var target *InvalidSeparatorError` matches it.

</details>

## Task 3.3 — Implement the algorithm

Implement `(*Slugifier).Make` following the spec (steps 2–5), and the package-level
`Make` on top of a default `Slugifier`.

- [ ] `slug.Make("  --Hello, World!--  ")` is `"hello-world"`
- [ ] `WithMaxLen` cuts at word boundaries and never leaves a trailing separator

<details class="hint">
<summary>Hint 1 — one pass with strings.Builder</summary>

Range over the string (you get runes). Write ASCII letters and digits into a
`strings.Builder`. For anything else, don't write a separator immediately:
remember that one is *pending*, and write it before the next letter, unless the
builder is still empty.

</details>

<details class="hint">
<summary>Hint 2 — truncation</summary>

A private `func truncate(slug string, maxLen int, sep rune) string`. The slug is
pure ASCII, so byte indices are character boundaries and `slug[:maxLen]` is safe.
`strings.LastIndexByte` finds the last separator.

</details>

## Task 3.4 — Document everything

Write a package comment (`// Package slug …` directly above `package slug`) with
an example, and a doc comment on every exported name, starting with that name.
Then read your docs the way users will:

- [ ] `go doc -all .` reads well
- [ ] `go vet ./...` passes

<details class="hint">
<summary>Hint 1</summary>

Doc comments support [links](https://go.dev/doc/comment#links) like `[New]`
and `[*InvalidSeparatorError]`, and indented code blocks. See
[Go Doc Comments](https://go.dev/doc/comment).

</details>

<details class="solution">
<summary>Solution for tasks 3.1–3.4: <code>slug.go</code></summary>

```go
{{#include ../../solutions/go/03-library/slug.go}}
```

Worth noticing:

- `var defaultSlugifier, _ = New()` ignores an error that can't happen (no
  options). A `Slugifier` never changes after `New`, so sharing one is safe for
  concurrent use, and the doc comment promises it.
- `maxLen` uses `-1` for "no limit" internally, so users never see the sentinel.
- `isASCIIPunct` spells out the exact set from the spec. `unicode.IsPunct` would
  also accept non-ASCII punctuation and reject symbols like `+`.

```sh
git add -A && git commit -m "Implement Make for ASCII text"
```

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify go 3
```

The checker builds a small program against *your* package and runs every ASCII
case from the [spec vectors](../spec/slug.md#test-vectors) through it.

</div>

## Going further

- Read [Keeping your modules compatible](https://go.dev/blog/module-compatibility):
  functional options are one of its recommendations.
- Benchmark `Make` with a `func BenchmarkMake(b *testing.B)` and `b.Loop()`. How many
  allocations does it make (`go test -bench . -benchmem`)?

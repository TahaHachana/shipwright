# slug

[![CI](https://github.com/your-user/slug/actions/workflows/ci.yml/badge.svg)](https://github.com/your-user/slug/actions/workflows/ci.yml)
[![Go Reference](https://pkg.go.dev/badge/github.com/your-user/slug.svg)](https://pkg.go.dev/github.com/your-user/slug)

Turn any text into a clean, URL-friendly slug — as a Go package or a command-line tool.

```text
"Crème Brûlée: a recipe!"  ->  creme-brulee-a-recipe
```

## Install the CLI

Download a prebuilt binary for Linux, macOS or Windows from the
[releases page](https://github.com/your-user/slug/releases), or build it with Go:

```sh
go install github.com/your-user/slug/cmd/slug@latest
```

## Use the CLI

```console
$ slug "Hello, World!"
hello-world
$ slug --sep _ --max 9 "one two three"
one_two
$ printf 'First post\nSecond post\n' | slug
first-post
second-post
```

Flags come before the text. Run `slug --help` for all of them.

## Use the package

```sh
go get github.com/your-user/slug
```

```go
package main

import (
	"fmt"
	"log"

	"github.com/your-user/slug"
)

func main() {
	fmt.Println(slug.Make("Crème Brûlée")) // creme-brulee

	s, err := slug.New(slug.WithSeparator('_'), slug.WithMaxLen(9))
	if err != nil {
		log.Fatal(err)
	}
	fmt.Println(s.Make("one two three")) // one_two
}
```

Full API documentation: `go doc -all github.com/your-user/slug`, or on
[pkg.go.dev](https://pkg.go.dev/github.com/your-user/slug).

## Supported Go versions

The two most recent major Go releases, like Go itself. The minimum is the
`go` line in [go.mod](go.mod); raising it is announced in the
[changelog](CHANGELOG.md).

## Contributing

Contributions are welcome! Please read [CONTRIBUTING.md](CONTRIBUTING.md) first.
Everyone taking part is expected to follow the [Code of Conduct](CODE_OF_CONDUCT.md).
To report a security problem, see [SECURITY.md](SECURITY.md).

## License

[MIT](LICENSE)

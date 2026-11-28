// Command slug turns text into URL-friendly slugs.
//
// Usage:
//
//	slug [flags] [text ...]
//
// With no text arguments, every line of standard input is slugified.
// The SLUG_SEP and SLUG_MAX environment variables set defaults for --sep and
// --max; flags take precedence.
package main

import (
	"bufio"
	"errors"
	"flag"
	"fmt"
	"io"
	"os"
	"runtime/debug"
	"strconv"
	"strings"

	"github.com/your-user/slug"
)

// version can be set at build time, as release builds do:
//
//	go build -ldflags "-X main.version=v1.2.3"
var version = ""

// currentVersion prefers the version set at build time, then the module
// version recorded by the go command. That is "v0.1.0" for
// `go install github.com/your-user/slug/cmd/slug@v0.1.0`, and for local builds
// it's derived from the git tags of the checkout (with "+dirty" for
// uncommitted changes).
func currentVersion() string {
	if version != "" {
		return version
	}
	if info, ok := debug.ReadBuildInfo(); ok && info.Main.Version != "" {
		return info.Main.Version
	}
	return "(devel)"
}

func main() {
	os.Exit(run(os.Args[1:], os.Getenv, os.Stdin, os.Stdout, os.Stderr))
}

// separatorFlag validates -sep through the library, so the CLI never
// duplicates the rule for what a valid separator is.
type separatorFlag struct{ sep rune }

func (f *separatorFlag) String() string { return string(f.sep) }

func (f *separatorFlag) Set(value string) error {
	r := []rune(value)
	if len(r) != 1 {
		return errors.New("expected exactly one character")
	}
	if _, err := slug.New(slug.WithSeparator(r[0])); err != nil {
		return err
	}
	f.sep = r[0]
	return nil
}

// run is the whole program, with its inputs and outputs passed in, so tests
// can call it directly. It returns the exit code. getenv reads environment
// variables; an empty value counts as unset.
func run(args []string, getenv func(string) string, stdin io.Reader, stdout, stderr io.Writer) int {
	fs := flag.NewFlagSet("slug", flag.ContinueOnError)
	fs.SetOutput(stderr)

	sep := separatorFlag{sep: slug.DefaultSeparator}
	var maxLen int
	var keepCase, showVersion bool
	fs.Var(&sep, "sep", "separator between words, an ASCII punctuation `char`")
	fs.Var(&sep, "s", "shorthand for --sep")
	fs.IntVar(&maxLen, "max", 0, "maximum slug length `n`, cut at a word boundary when possible")
	fs.IntVar(&maxLen, "m", 0, "shorthand for --max")
	fs.BoolVar(&keepCase, "keep-case", false, "keep the original letter case")
	fs.BoolVar(&keepCase, "k", false, "shorthand for --keep-case")
	fs.BoolVar(&showVersion, "version", false, "print the version and exit")
	fs.BoolVar(&showVersion, "V", false, "shorthand for --version")
	fs.Usage = func() {
		fmt.Fprintln(stderr, "Turn text into clean, URL-friendly slugs.")
		fmt.Fprintln(stderr, "\nUsage: slug [flags] [text ...]")
		fmt.Fprintln(stderr, "\nWith no text, every line of standard input is slugified.\n\nFlags:")
		fs.PrintDefaults()
		fmt.Fprintln(stderr, "\nEnvironment:\n  SLUG_SEP\tdefault for --sep\n  SLUG_MAX\tdefault for --max")
	}

	// Environment defaults are applied before parsing, so flags override them.
	maxSet := false
	if v := getenv("SLUG_SEP"); v != "" {
		if err := sep.Set(v); err != nil {
			fmt.Fprintf(stderr, "invalid SLUG_SEP %q: %v\n", v, err)
			return 2
		}
	}
	if v := getenv("SLUG_MAX"); v != "" {
		n, err := strconv.Atoi(v)
		if err != nil {
			fmt.Fprintf(stderr, "invalid SLUG_MAX %q: not a number\n", v)
			return 2
		}
		maxLen, maxSet = n, true
	}

	if err := fs.Parse(args); err != nil {
		if errors.Is(err, flag.ErrHelp) {
			return 0
		}
		return 2 // the flag package has already printed the error and usage
	}
	if showVersion {
		fmt.Fprintln(stdout, "slug", currentVersion())
		return 0
	}

	fs.Visit(func(f *flag.Flag) {
		if f.Name == "m" || f.Name == "max" {
			maxSet = true
		}
	})
	opts := []slug.Option{slug.WithSeparator(sep.sep)}
	if maxSet {
		opts = append(opts, slug.WithMaxLen(maxLen))
	}
	if keepCase {
		opts = append(opts, slug.WithKeepCase())
	}
	s, err := slug.New(opts...)
	if err != nil {
		fmt.Fprintln(stderr, err)
		return 2
	}

	out := bufio.NewWriter(stdout)
	if fs.NArg() > 0 {
		fmt.Fprintln(out, s.Make(strings.Join(fs.Args(), " ")))
	} else {
		lines := bufio.NewScanner(stdin)
		lines.Buffer(nil, 1<<20) // allow lines up to 1 MiB
		for lines.Scan() {
			fmt.Fprintln(out, s.Make(lines.Text()))
		}
		if err := lines.Err(); err != nil {
			fmt.Fprintln(stderr, "slug:", err)
			return 1
		}
	}
	if err := out.Flush(); err != nil {
		fmt.Fprintln(stderr, "slug:", err)
		return 1
	}
	return 0
}

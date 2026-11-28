// Shipwright probe: runs the official spec vectors against the reader's
// package. Built in a temporary module that replaces the reader's module
// path with their checkout.
package main

import (
	"encoding/json"
	"fmt"
	"os"

	"MODULE_PATH"
)

type vectors struct {
	Cases []struct {
		Name    string `json:"name"`
		Input   string `json:"input"`
		Options struct {
			Separator *string `json:"separator"`
			MaxLen    *int    `json:"max_len"`
			KeepCase  bool    `json:"keep_case"`
		} `json:"options"`
		Expected string `json:"expected"`
		Unicode  bool   `json:"unicode"`
	} `json:"cases"`
	InvalidSeparators []string `json:"invalid_separators"`
}

func main() {
	data, err := os.ReadFile(os.Getenv("SHIPWRIGHT_VECTORS"))
	if err != nil {
		panic(err)
	}
	var v vectors
	if err := json.Unmarshal(data, &v); err != nil {
		panic(err)
	}
	unicode := os.Getenv("SHIPWRIGHT_UNICODE") == "1"

	failures, total := 0, 0
	check := func(ok bool, format string, args ...any) {
		total++
		if !ok {
			failures++
			fmt.Printf(format+"\n", args...)
		}
	}

	def, err := slug.New()
	check(err == nil && def.Make("Hello World") == slug.Make("Hello World"),
		"slug.Make(text) differs from New().Make(text)")

	for _, c := range v.Cases {
		if c.Unicode && !unicode {
			continue
		}
		var opts []slug.Option
		if c.Options.Separator != nil {
			opts = append(opts, slug.WithSeparator([]rune(*c.Options.Separator)[0]))
		}
		if c.Options.MaxLen != nil {
			opts = append(opts, slug.WithMaxLen(*c.Options.MaxLen))
		}
		if c.Options.KeepCase {
			opts = append(opts, slug.WithKeepCase())
		}
		s, err := slug.New(opts...)
		if err != nil {
			check(false, "%s: New returned %v", c.Name, err)
			continue
		}
		got := s.Make(c.Input)
		check(got == c.Expected, "%s: input %q gave %q, expected %q", c.Name, c.Input, got, c.Expected)
	}

	for _, sep := range v.InvalidSeparators {
		_, err := slug.New(slug.WithSeparator([]rune(sep)[0]))
		check(err != nil, "separator %q was accepted but must be rejected", sep)
	}

	if failures > 0 {
		fmt.Printf("%d of %d spec checks failed\n", failures, total)
		os.Exit(1)
	}
	fmt.Printf("%d spec checks passed\n", total)
}

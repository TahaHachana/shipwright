package slug_test

// External tests live in package slug_test: like a user, they only see the
// exported API.

import (
	"encoding/json"
	"os"
	"testing"

	"github.com/your-user/slug"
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

// loadVectors reads testdata/vectors.json. `go test` runs in the package
// directory, and the go tool ignores directories named testdata when building.
func loadVectors(t *testing.T) vectors {
	t.Helper()
	data, err := os.ReadFile("testdata/vectors.json")
	if err != nil {
		t.Fatal(err)
	}
	var v vectors
	if err := json.Unmarshal(data, &v); err != nil {
		t.Fatal(err)
	}
	return v
}

func onlyRune(t *testing.T, s string) rune {
	t.Helper()
	r := []rune(s)
	if len(r) != 1 {
		t.Fatalf("separator %q is not a single character", s)
	}
	return r[0]
}

func TestSpecVectors(t *testing.T) {
	for _, c := range loadVectors(t).Cases {
		t.Run(c.Name, func(t *testing.T) {
			if c.Unicode {
				t.Skip("transliteration arrives in stage 5")
			}
			var opts []slug.Option
			if c.Options.Separator != nil {
				opts = append(opts, slug.WithSeparator(onlyRune(t, *c.Options.Separator)))
			}
			if c.Options.MaxLen != nil {
				opts = append(opts, slug.WithMaxLen(*c.Options.MaxLen))
			}
			if c.Options.KeepCase {
				opts = append(opts, slug.WithKeepCase())
			}
			s, err := slug.New(opts...)
			if err != nil {
				t.Fatal(err)
			}
			if got := s.Make(c.Input); got != c.Expected {
				t.Errorf("Make(%q) = %q, want %q", c.Input, got, c.Expected)
			}
		})
	}
}

func TestSpecInvalidSeparators(t *testing.T) {
	for _, sep := range loadVectors(t).InvalidSeparators {
		if _, err := slug.New(slug.WithSeparator(onlyRune(t, sep))); err == nil {
			t.Errorf("separator %q was accepted", sep)
		}
	}
}

package slug

// Internal tests live in package slug itself, so they can reach unexported
// identifiers such as truncate.

import (
	"errors"
	"testing"
)

func TestDefaultSeparatorIsDash(t *testing.T) {
	if got := Make("a b"); got != "a-b" {
		t.Errorf(`Make("a b") = %q, want "a-b"`, got)
	}
}

func TestAcceptsASCIIPunctuation(t *testing.T) {
	for _, sep := range []rune{'-', '_', '.', '~', '+'} {
		if _, err := New(WithSeparator(sep)); err != nil {
			t.Errorf("WithSeparator(%q) failed: %v", sep, err)
		}
	}
}

func TestRejectsOtherSeparators(t *testing.T) {
	_, err := New(WithSeparator('x'))
	var sepErr *InvalidSeparatorError
	if !errors.As(err, &sepErr) {
		t.Fatalf("New(WithSeparator('x')) error = %v, want *InvalidSeparatorError", err)
	}
	if sepErr.Separator != 'x' {
		t.Errorf("Separator = %q, want 'x'", sepErr.Separator)
	}
}

func TestRejectsNegativeMaxLen(t *testing.T) {
	if _, err := New(WithMaxLen(-1)); !errors.Is(err, ErrNegativeMaxLen) {
		t.Errorf("New(WithMaxLen(-1)) error = %v, want ErrNegativeMaxLen", err)
	}
}

func TestNonASCIILettersActAsSeparators(t *testing.T) {
	// Until we add transliteration, anything outside ASCII splits words.
	if got := Make("café au lait"); got != "caf-au-lait" {
		t.Errorf("got %q", got)
	}
}

func TestTruncate(t *testing.T) {
	tests := []struct {
		slug   string
		maxLen int
		want   string
	}{
		{"hello-world", 11, "hello-world"},
		{"hello-world", 5, "hello"},
		{"hello-world", 6, "hello"},
		{"hello-world", 8, "hello"},
		{"hello", 3, "hel"},
		{"hello", 0, ""},
		{"", 3, ""},
	}
	for _, tt := range tests {
		if got := truncate(tt.slug, tt.maxLen, '-'); got != tt.want {
			t.Errorf("truncate(%q, %d) = %q, want %q", tt.slug, tt.maxLen, got, tt.want)
		}
	}
}

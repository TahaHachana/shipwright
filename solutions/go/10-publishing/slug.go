// Package slug turns arbitrary text into clean, URL-friendly slugs.
//
// For the default behaviour, call [Make]:
//
//	slug.Make("Hello, World!") // "hello-world"
//
// To change the separator, limit the length or keep the letter case, build a
// [Slugifier] with [New] and options such as [WithSeparator].
package slug

import (
	"errors"
	"fmt"
	"strings"

	anyascii "github.com/anyascii/go"
)

// DefaultSeparator is placed between words unless [WithSeparator] says otherwise.
const DefaultSeparator = '-'

// Slugifier makes slugs with a fixed set of options. Create one with [New];
// it is safe for concurrent use.
type Slugifier struct {
	separator rune
	maxLen    int // negative means no limit
	keepCase  bool
}

// An Option configures a [Slugifier]. Options are applied in order by [New].
type Option func(*Slugifier) error

// InvalidSeparatorError reports a separator that is not ASCII punctuation.
type InvalidSeparatorError struct {
	Separator rune
}

func (e *InvalidSeparatorError) Error() string {
	return fmt.Sprintf("slug: invalid separator %q: expected an ASCII punctuation character", e.Separator)
}

// ErrNegativeMaxLen is returned by [New] when [WithMaxLen] gets a negative length.
var ErrNegativeMaxLen = errors.New("slug: maximum length must not be negative")

// WithSeparator puts sep between words instead of [DefaultSeparator].
// [New] returns an [*InvalidSeparatorError] unless sep is ASCII punctuation,
// such as '-', '_' or '.'.
func WithSeparator(sep rune) Option {
	return func(s *Slugifier) error {
		if !isASCIIPunct(sep) {
			return &InvalidSeparatorError{Separator: sep}
		}
		s.separator = sep
		return nil
	}
}

// WithMaxLen limits slugs to at most n characters. The slug is cut at the
// last word boundary that fits; a single word longer than n is cut mid-word.
func WithMaxLen(n int) Option {
	return func(s *Slugifier) error {
		if n < 0 {
			return ErrNegativeMaxLen
		}
		s.maxLen = n
		return nil
	}
}

// WithKeepCase keeps the original letter case instead of lowercasing.
func WithKeepCase() Option {
	return func(s *Slugifier) error {
		s.keepCase = true
		return nil
	}
}

// New returns a Slugifier configured by opts, or the first error an option
// reports.
func New(opts ...Option) (*Slugifier, error) {
	s := &Slugifier{separator: DefaultSeparator, maxLen: -1}
	for _, opt := range opts {
		if err := opt(s); err != nil {
			return nil, err
		}
	}
	return s, nil
}

var defaultSlugifier, _ = New()

// Make returns the slug of text with the default options.
func Make(text string) string {
	return defaultSlugifier.Make(text)
}

// Make returns the slug of text.
//
// The text is first transliterated to ASCII ("Crème" becomes "Creme"). Then
// every run of characters that are not ASCII letters or digits becomes a
// single separator, and separators at both ends are removed.
func (s *Slugifier) Make(text string) string {
	ascii := anyascii.Transliterate(text)
	var b strings.Builder
	b.Grow(len(ascii))
	pendingSeparator := false

	for _, r := range ascii {
		if !isASCIIAlnum(r) {
			pendingSeparator = true
			continue
		}
		if pendingSeparator && b.Len() > 0 {
			b.WriteRune(s.separator)
		}
		pendingSeparator = false
		if !s.keepCase && 'A' <= r && r <= 'Z' {
			r += 'a' - 'A'
		}
		b.WriteRune(r)
	}

	if s.maxLen < 0 {
		return b.String()
	}
	return truncate(b.String(), s.maxLen, s.separator)
}

// truncate cuts slug to at most maxLen bytes, preferring a word boundary.
// slug only ever contains ASCII, so every byte index is a character boundary.
func truncate(slug string, maxLen int, sep rune) string {
	if len(slug) <= maxLen {
		return slug
	}
	head := slug[:maxLen]
	if rune(slug[maxLen]) == sep {
		return head
	}
	if i := strings.LastIndexByte(head, byte(sep)); i >= 0 {
		return head[:i]
	}
	return head
}

func isASCIIAlnum(r rune) bool {
	return 'a' <= r && r <= 'z' || 'A' <= r && r <= 'Z' || '0' <= r && r <= '9'
}

func isASCIIPunct(r rune) bool {
	return r < 0x80 && strings.ContainsRune("!\"#$%&'()*+,-./:;<=>?@[\\]^_`{|}~", r)
}

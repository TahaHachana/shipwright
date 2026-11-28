package slug_test

import (
	"fmt"

	"github.com/your-user/slug"
)

// Example functions are compiled and run by `go test`: the output must match
// the "Output:" comment. pkg.go.dev shows them in the documentation.

func ExampleMake() {
	fmt.Println(slug.Make("  Hello, World! "))
	// Output: hello-world
}

func ExampleMake_unicode() {
	fmt.Println(slug.Make("Crème Brûlée"))
	// Output: creme-brulee
}

func ExampleNew() {
	s, err := slug.New(slug.WithSeparator('_'), slug.WithMaxLen(9))
	if err != nil {
		panic(err)
	}
	fmt.Println(s.Make("one two three"))
	// Output: one_two
}

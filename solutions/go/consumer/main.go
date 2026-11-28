// Command blog-permalinks is a tiny program that depends on our library.
package main

import (
	"fmt"

	"github.com/your-user/slug"
)

func main() {
	titles := []string{"Hello, World!", "Crème Brûlée: a recipe", "Go 1.27 is here"}
	for _, title := range titles {
		fmt.Printf("/blog/%s\n", slug.Make(title))
	}
}

/* A tiny program that depends on our installed library. */
#include <stdio.h>

#include <slug/slug.h>

int main(void) {
    const char *titles[] = {"Hello, World!",
                            "Cr\xc3\xa8me Br\xc3\xbbl\xc3\xa9"
                            "e: a recipe",
                            "C23 is here"};
    for (size_t i = 0; i < sizeof titles / sizeof titles[0]; i++) {
        char *slug = slug_slugify(titles[i]);
        if (slug == NULL) {
            return 1;
        }
        printf("/blog/%s\n", slug);
        slug_free(slug);
    }
    return 0;
}

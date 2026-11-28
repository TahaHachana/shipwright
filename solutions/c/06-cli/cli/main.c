/*
 * The `slug` command-line tool.
 *
 * Arguments are parsed by hand: getopt_long() is not available on Windows
 * (MSVC), and the rules here are simple enough.
 */
#include <errno.h>
#include <signal.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "slug/slug.h"

enum { EXIT_USAGE = 2 };

static void print_help(void) {
    fputs("Turn text into clean, URL-friendly slugs.\n"
          "\n"
          "Usage: slug [OPTIONS] [TEXT]...\n"
          "\n"
          "Several TEXT arguments are joined with spaces. Without any, each line of\n"
          "standard input is slugified.\n"
          "\n"
          "Options:\n"
          "  -s, --sep CHAR    separator between words, ASCII punctuation (default: -)\n"
          "  -m, --max N       maximum slug length, cut at a word boundary when possible\n"
          "  -k, --keep-case   keep the original letter case\n"
          "  -h, --help        print this help\n"
          "  -V, --version     print the version\n",
          stdout);
}

static int usage_error(const char *message, const char *value) {
    fprintf(stderr, "slug: %s '%s'\nTry 'slug --help' for more information.\n", message, value);
    return EXIT_USAGE;
}

/* Parse a non-negative decimal number, rejecting overflow and junk. */
static bool parse_size(const char *s, size_t *out) {
    size_t value = 0;
    if (*s == '\0') {
        return false;
    }
    for (; *s != '\0'; s++) {
        if (*s < '0' || *s > '9') {
            return false;
        }
        size_t digit = (size_t)(*s - '0');
        if (value > (SIZE_MAX - digit) / 10) {
            return false;
        }
        value = value * 10 + digit;
    }
    *out = value;
    return true;
}

static int set_separator(slug_options *options, const char *value) {
    if (strlen(value) != 1) {
        return usage_error("invalid separator (expected exactly one character):", value);
    }
    options->separator = value[0];
    if (slug_options_validate(options) != SLUG_OK) {
        return usage_error("invalid separator (expected ASCII punctuation):", value);
    }
    return 0;
}

static int set_max_len(slug_options *options, const char *value) {
    if (!parse_size(value, &options->max_len)) {
        return usage_error("invalid maximum length (expected a non-negative number):", value);
    }
    return 0;
}

/* Print one slug. Returns 0, or 1 when out of memory. */
static int print_slug(const char *text, const slug_options *options) {
    char *slug = NULL;
    slug_status status = slug_slugify_with(text, options, &slug);
    if (status != SLUG_OK) {
        fprintf(stderr, "slug: %s\n", slug_status_message(status));
        return 1;
    }
    fputs(slug, stdout);
    fputc('\n', stdout);
    slug_free(slug);
    return 0;
}

static int slugify_words(int count, char **words, const slug_options *options) {
    size_t len = 1;
    for (int i = 0; i < count; i++) {
        len += strlen(words[i]) + 1;
    }
    char *text = malloc(len);
    if (text == NULL) {
        fputs("slug: out of memory\n", stderr);
        return 1;
    }
    text[0] = '\0';
    for (int i = 0; i < count; i++) {
        if (i > 0) {
            strcat(text, " ");
        }
        strcat(text, words[i]);
    }
    int result = print_slug(text, options);
    free(text);
    return result;
}

/* Slugify every line of stdin. Lines may be of any length. */
static int slugify_lines(const slug_options *options) {
    size_t cap = 256;
    char *line = malloc(cap);
    if (line == NULL) {
        fputs("slug: out of memory\n", stderr);
        return 1;
    }
    int result = 0;
    size_t len = 0;
    while (fgets(line + len, (int)(cap - len), stdin) != NULL) {
        len += strlen(line + len);
        if (len > 0 && line[len - 1] != '\n' && !feof(stdin)) {
            /* The line didn't fit: grow the buffer and read the rest. */
            char *bigger = realloc(line, cap * 2);
            if (bigger == NULL) {
                fputs("slug: out of memory\n", stderr);
                result = 1;
                break;
            }
            line = bigger;
            cap *= 2;
            continue;
        }
        while (len > 0 && (line[len - 1] == '\n' || line[len - 1] == '\r')) {
            line[--len] = '\0';
        }
        if ((result = print_slug(line, options)) != 0) {
            break;
        }
        len = 0;
    }
    if (result == 0 && ferror(stdin)) {
        fprintf(stderr, "slug: error reading standard input: %s\n", strerror(errno));
        result = 1;
    }
    free(line);
    return result;
}

int main(int argc, char **argv) {
#ifdef SIGPIPE
    /* `slug < big.txt | head` closes our stdout early. Without this, the
     * process is killed by SIGPIPE; with it, writes fail with EPIPE. */
    signal(SIGPIPE, SIG_IGN);
#endif

    slug_options options = slug_options_default();
    char **words = malloc(sizeof *words * (size_t)argc);
    if (words == NULL) {
        fputs("slug: out of memory\n", stderr);
        return 1;
    }
    int word_count = 0;
    bool options_ended = false;
    int result = 0;

    for (int i = 1; i < argc && result == 0; i++) {
        char *arg = argv[i];
        if (options_ended || arg[0] != '-' || arg[1] == '\0') {
            words[word_count++] = arg; /* text, including a lone "-" */
        } else if (strcmp(arg, "--") == 0) {
            options_ended = true;
        } else if (strcmp(arg, "-h") == 0 || strcmp(arg, "--help") == 0) {
            print_help();
            free(words);
            return 0;
        } else if (strcmp(arg, "-V") == 0 || strcmp(arg, "--version") == 0) {
            printf("slug %s\n", slug_version());
            free(words);
            return 0;
        } else if (strcmp(arg, "-k") == 0 || strcmp(arg, "--keep-case") == 0) {
            options.keep_case = true;
        } else if (strncmp(arg, "--sep=", 6) == 0) {
            result = set_separator(&options, arg + 6);
        } else if (strncmp(arg, "--max=", 6) == 0) {
            result = set_max_len(&options, arg + 6);
        } else if (strcmp(arg, "-s") == 0 || strcmp(arg, "--sep") == 0 || strcmp(arg, "-m") == 0 ||
                   strcmp(arg, "--max") == 0) {
            if (i + 1 >= argc) {
                result = usage_error("missing value for", arg);
            } else if (arg[1] == 's' || arg[2] == 's') {
                result = set_separator(&options, argv[++i]);
            } else {
                result = set_max_len(&options, argv[++i]);
            }
        } else {
            result = usage_error("unknown option", arg);
        }
    }

    if (result == 0) {
        result =
            word_count > 0 ? slugify_words(word_count, words, &options) : slugify_lines(&options);
    }
    free(words);

    if (fflush(stdout) != 0 || ferror(stdout)) {
        if (errno == EPIPE) {
            return result; /* the reader went away: not an error */
        }
        fprintf(stderr, "slug: error writing output: %s\n", strerror(errno));
        return 1;
    }
    return result;
}

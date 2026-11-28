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
          "  -V, --version     print the version\n"
          "\n"
          "Environment:\n"
          "  SLUG_SEP, SLUG_MAX  defaults for --sep and --max\n",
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
        value = (value * 10) + digit;
    }
    *out = value;
    return true;
}

/* Set the separator from @p value. @p what names the source in messages. */
static int set_separator(slug_options *options, const char *value, const char *what) {
    char message[96];
    if (strlen(value) != 1) {
        snprintf(message, sizeof message, "invalid %s (expected exactly one character):", what);
        return usage_error(message, value);
    }
    options->separator = value[0];
    if (slug_options_validate(options) != SLUG_OK) {
        snprintf(message, sizeof message, "invalid %s (expected ASCII punctuation):", what);
        return usage_error(message, value);
    }
    return 0;
}

static int set_max_len(slug_options *options, const char *value, const char *what) {
    if (!parse_size(value, &options->max_len)) {
        char message[96];
        snprintf(message, sizeof message, "invalid %s (expected a non-negative number):", what);
        return usage_error(message, value);
    }
    return 0;
}

/* SLUG_SEP and SLUG_MAX set defaults; command-line options override them. */
static int apply_environment(slug_options *options) {
    const char *sep = getenv("SLUG_SEP");
    if (sep != NULL && *sep != '\0') {
        int result = set_separator(options, sep, "SLUG_SEP");
        if (result != 0) {
            return result;
        }
    }
    const char *max = getenv("SLUG_MAX");
    if (max != NULL && *max != '\0') {
        return set_max_len(options, max, "SLUG_MAX");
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
    size_t total = 1;
    for (int i = 0; i < count; i++) {
        total += strlen(words[i]) + 1;
    }
    char *text = malloc(total);
    if (text == NULL) {
        fputs("slug: out of memory\n", stderr);
        return 1;
    }
    /* Join with spaces, tracking the end (repeated strcat would rescan). */
    size_t len = 0;
    for (int i = 0; i < count; i++) {
        if (i > 0) {
            text[len++] = ' ';
        }
        size_t word_len = strlen(words[i]);
        memcpy(text + len, words[i], word_len);
        len += word_len;
    }
    text[len] = '\0';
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
        result = print_slug(line, options);
        if (result != 0) {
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

enum action { ACTION_SLUGIFY, ACTION_HELP, ACTION_VERSION };

struct cli {
    enum action action;
    slug_options options;
    char **words; /* the TEXT arguments */
    int word_count;
};

/* Handle the option at argv[*i], advancing *i past its value if it has one. */
static int parse_option(struct cli *cli, int argc, char **argv, int *i) {
    const char *arg = argv[*i];
    if (strcmp(arg, "-h") == 0 || strcmp(arg, "--help") == 0) {
        cli->action = ACTION_HELP;
    } else if (strcmp(arg, "-V") == 0 || strcmp(arg, "--version") == 0) {
        cli->action = ACTION_VERSION;
    } else if (strcmp(arg, "-k") == 0 || strcmp(arg, "--keep-case") == 0) {
        cli->options.keep_case = true;
    } else if (strncmp(arg, "--sep=", 6) == 0) {
        return set_separator(&cli->options, arg + 6, "separator");
    } else if (strncmp(arg, "--max=", 6) == 0) {
        return set_max_len(&cli->options, arg + 6, "maximum length");
    } else if (strcmp(arg, "-s") == 0 || strcmp(arg, "--sep") == 0) {
        return *i + 1 < argc ? set_separator(&cli->options, argv[++*i], "separator")
                             : usage_error("missing value for", arg);
    } else if (strcmp(arg, "-m") == 0 || strcmp(arg, "--max") == 0) {
        return *i + 1 < argc ? set_max_len(&cli->options, argv[++*i], "maximum length")
                             : usage_error("missing value for", arg);
    } else {
        return usage_error("unknown option", arg);
    }
    return 0;
}

/* Fill *cli from the command line. Returns 0 or EXIT_USAGE. */
static int parse_args(struct cli *cli, int argc, char **argv) {
    bool options_ended = false;
    for (int i = 1; i < argc && cli->action == ACTION_SLUGIFY; i++) {
        char *arg = argv[i];
        if (options_ended || arg[0] != '-' || arg[1] == '\0') {
            cli->words[cli->word_count++] = arg; /* text, including a lone "-" */
        } else if (strcmp(arg, "--") == 0) {
            options_ended = true;
        } else {
            int result = parse_option(cli, argc, argv, &i);
            if (result != 0) {
                return result;
            }
        }
    }
    return 0;
}

int main(int argc, char **argv) {
#ifdef SIGPIPE
    /* `slug < big.txt | head` closes our stdout early. Without this, the
     * process is killed by SIGPIPE; with it, writes fail with EPIPE. */
    signal(SIGPIPE, SIG_IGN);
#endif

    struct cli cli = {ACTION_SLUGIFY, slug_options_default(), NULL, 0};
    cli.words = malloc(sizeof *cli.words * (size_t)argc);
    if (cli.words == NULL) {
        fputs("slug: out of memory\n", stderr);
        return 1;
    }

    int result = apply_environment(&cli.options);
    if (result == 0) {
        result = parse_args(&cli, argc, argv);
    }
    if (result == 0) {
        switch (cli.action) {
        case ACTION_HELP:
            print_help();
            break;
        case ACTION_VERSION:
            printf("slug %s\n", slug_version());
            break;
        case ACTION_SLUGIFY:
            result = cli.word_count > 0 ? slugify_words(cli.word_count, cli.words, &cli.options)
                                        : slugify_lines(&cli.options);
            break;
        }
    }
    free(cli.words);

    if (fflush(stdout) != 0 || ferror(stdout)) {
        if (errno == EPIPE) {
            return result; /* the reader went away: not an error */
        }
        fprintf(stderr, "slug: error writing output: %s\n", strerror(errno));
        return 1;
    }
    return result;
}

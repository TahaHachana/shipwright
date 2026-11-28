// The `slug` command-line tool.
#include <cerrno>
#include <csignal>
#include <cstddef>
#include <cstdlib>
#include <cstring>
#include <iostream>
#include <optional>
#include <string>
#include <vector>

#include <CLI/CLI.hpp>

#include "slug/slug.hpp"

namespace {

constexpr int exit_usage = 2;

// Validate --sep through the library, so the rule lives in one place.
// CLI11 validators return an empty string on success, or the error message.
std::string check_separator(const std::string &value) {
    if (value.size() != 1) {
        return "invalid separator '" + value + "': expected exactly one character";
    }
    try {
        slug::Options{}.separator(value[0]);
    } catch (const slug::InvalidSeparator &error) {
        return error.what();
    }
    return {};
}

int slugify_lines(const slug::Options &options) {
    std::string line;
    while (std::getline(std::cin, line) && std::cout) {
        if (!line.empty() && line.back() == '\r') {
            line.pop_back();
        }
        std::cout << slug::slugify(line, options) << '\n';
    }
    if (std::cin.bad()) {
        std::cerr << "slug: error reading standard input\n";
        return 1;
    }
    return 0;
}

} // namespace

// NOLINTNEXTLINE(misc-const-correctness): main's signature is set by the standard.
int main(int argc, char **argv) {
#ifdef SIGPIPE
    // `slug < big.txt | head` closes our stdout early. Without this, the
    // process is killed by SIGPIPE; with it, writes fail with EPIPE.
    static_cast<void>(std::signal(SIGPIPE, SIG_IGN));
#endif
    std::ios::sync_with_stdio(false);

    CLI::App app{"Turn text into clean, URL-friendly slugs.", "slug"};
    app.footer("Several TEXT arguments are joined with spaces. Without any, each line of "
               "standard input is slugified.");

    std::vector<std::string> words;
    std::string separator = "-";
    std::optional<std::size_t> max_len;
    bool keep_case = false;
    app.add_option("text", words, "Text to slugify");
    // envname: SLUG_SEP and SLUG_MAX set defaults; the command line wins.
    app.add_option("-s,--sep", separator, "Separator between words, ASCII punctuation")
        ->check(check_separator)
        ->default_str("-")
        ->envname("SLUG_SEP");
    app.add_option("-m,--max", max_len, "Maximum slug length, cut at a word boundary")
        ->envname("SLUG_MAX");
    app.add_flag("-k,--keep-case", keep_case, "Keep the original letter case");
    app.set_version_flag("-V,--version", "slug " + std::string{slug::version()});

    // CLI11 *silently ignores* an environment value that fails a validator
    // (conversion errors, like SLUG_MAX=ten, are reported). A typo in SLUG_SEP
    // must be an error, not a quiet fallback to '-': check it ourselves.
    if (const char *env = std::getenv("SLUG_SEP"); env != nullptr && *env != '\0') {
        if (const auto error = check_separator(env); !error.empty()) {
            std::cerr << "slug: SLUG_SEP: " << error << '\n';
            return exit_usage;
        }
    }

    try {
        app.parse(argc, argv);
    } catch (const CLI::Success &done) { // --help and --version
        return app.exit(done);
    } catch (const CLI::ParseError &error) {
        (void)app.exit(error); // prints the message; CLI11's own codes aren't the spec's
        return exit_usage;
    }

    auto options = slug::Options{}.separator(separator[0]).keep_case(keep_case);
    if (max_len) {
        options.max_len(*max_len);
    }

    int result = 0;
    if (!words.empty()) {
        std::string text;
        for (const auto &word : words) {
            text += text.empty() ? "" : " ";
            text += word;
        }
        std::cout << slug::slugify(text, options) << '\n';
    } else {
        result = slugify_lines(options);
    }

    std::cout.flush();
    if (!std::cout) {
        if (errno == EPIPE) {
            return result; // the reader went away: not an error
        }
        std::cerr << "slug: error writing output: " << std::strerror(errno) << '\n';
        return 1;
    }
    return result;
}

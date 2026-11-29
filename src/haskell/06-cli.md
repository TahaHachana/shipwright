# Stage 6 — The CLI & integration tests

<div class="stage-goal">

**Goal:** a `slug` command that follows the [spec's CLI](../spec/slug.md#command-line-interface),
including exit codes and UTF-8 handling, tested end to end by running the real
executable.

**Why it matters:** a CLI is an API too. Scripts depend on its output, flags and
exit codes, so they deserve the same care and tests as library functions.

</div>

## Task 6.1 — Parse the command line

Replace the placeholder in `app/Main.hs` with a parser built with
[optparse-applicative](https://hackage.haskell.org/package/optparse-applicative):

- arguments `TEXT...`: zero or more,
- `--sep/-s CHAR`, `--max/-m N`, `--keep-case/-k`, `--help/-h`, `--version/-V`,
- an invalid separator or a non-numeric `--max` is a **usage error**: message
  on stderr, exit code 2.

- [ ] `cabal run slug -- --help` lists every option
- [ ] `cabal run slug -- --sep x foo; echo $?` prints an error and `2`

<details class="hint">
<summary>Hint 1 — applicative parsers</summary>

A `Parser a` describes how to get an `a` from the command line, and parsers
combine with `<$>` and `<*>` like any applicative:

```haskell
data Args = Args Options [Text]

argsParser :: Parser Args
argsParser = Args <$> optionsParser <*> many (strArgument (metavar "TEXT..."))
```

`optional` turns a `Parser a` into a `Parser (Maybe a)`: `Nothing` when the flag
is missing. `switch` is a flag without a value.

</details>

<details class="hint">
<summary>Hint 2 — validate with the library</summary>

Don't re-implement the "ASCII punctuation" rule in the CLI. Give `--sep` an
`eitherReader` that calls `mkSeparator` and turns its `Left` into a message with
`displayException`. optparse-applicative then reports it as a usage error.

</details>

<details class="hint">
<summary>Hint 3 — exit code 2</summary>

optparse-applicative exits with code **1** on usage errors by default. The
spec says 2, like most Unix tools. The `failureCode 2` modifier of `info`
changes it.

</details>

<details class="hint">
<summary>Hint 4 — the version</summary>

Don't write the version in the code twice. For every package, cabal generates a
module `Paths_<package>` whose `version` comes from the `.cabal` file. List it in
both `other-modules` and `autogen-modules` of the executable.

</details>

## Task 6.2 — Do the work, robustly

- arguments → one slug from all arguments joined with spaces,
- no arguments → one slug per line of standard input,
- input and output are UTF-8, **whatever the locale says**,
- I/O errors: message on stderr, exit code 1. A closed pipe
  (`slug < big.txt | head -1`) is not an error.

- [ ] `printf 'a b\nc d\n' | cabal run -v0 slug` prints two slugs
- [ ] `LC_ALL=C cabal run -v0 slug -- "Crème Brûlée"` prints `creme-brulee`

<details class="hint">
<summary>Hint 1 — encodings</summary>

GHC decodes standard input, standard output *and* the command-line arguments
with the locale's encoding. In a minimal container or under `LC_ALL=C`, that's
ASCII, and `Crème` either crashes the program or comes out as garbage. At the
start of `main`: `hSetEncoding h utf8` for `stdin`, `stdout` and `stderr`, and
`setFileSystemEncoding utf8` (from `GHC.IO.Encoding`) for the arguments.

</details>

<details class="hint">
<summary>Hint 2 — broken pipes</summary>

When the reader of a pipe exits, writing raises an `IOException` whose
`ioe_type` is `ResourceVanished`. `catch` it around the work and treat it as
success. Output is buffered, so the error may only happen when the buffer is
flushed at exit, outside your `catch`: call `hFlush stdout` inside it.

</details>

<details class="solution">
<summary>Solution for tasks 6.1 and 6.2</summary>

`app/Main.hs`:

```haskell
{{#include ../../solutions/haskell/06-cli/app/Main.hs}}
```

The executable's stanza:

```text
{{#include ../../solutions/haskell/06-cli/slug.cabal:29:41}}
```

```console
$ cabal run -v0 slug -- --sep x foo
option --sep: invalid separator 'x': it must be an ASCII punctuation character

Usage: slug [-s|--sep CHAR] [-m|--max N] [-k|--keep-case] [TEXT...]
            [-V|--version]

  Turn text into clean, URL-friendly slugs.
```

</details>

## Task 6.3 — Test the executable end to end

Add a third test suite, `slug-cli-test`, in `test-cli/`, that runs the real
`slug` executable with [`process`](https://hackage.haskell.org/package/process)
and checks its output and exit code. Cover: arguments, several arguments, stdin,
options and their short forms, `--version`, and each kind of usage error.

Don't re-test every spec vector here. The library tests do that. Test what the
CLI adds: argument parsing, I/O and exit codes.

- [ ] `cabal test slug-cli-test` passes

<details class="hint">
<summary>Hint 1 — finding the executable</summary>

`build-tool-depends: slug:slug` in the test suite's stanza makes cabal build the
`slug` executable first and put it on the test's `PATH`. Then
`readCreateProcessWithExitCode (proc "slug" args) input` runs it and returns
`(ExitCode, stdout, stderr)`.

</details>

<details class="hint">
<summary>Hint 2 — a surprising failure</summary>

`slug --sep -- text` doesn't test a two-character separator: `--` means "end
of options" to almost every CLI parser. Write `--sep=ab` instead. And the test
program's own pipes use the locale's encoding too: `setLocaleEncoding utf8` at
the start of its `main`.

</details>

<details class="solution">
<summary>Solution</summary>

`test-cli/Main.hs`:

```haskell
{{#include ../../solutions/haskell/06-cli/test-cli/Main.hs}}
```

Its stanza in `slug.cabal`:

```text
{{#include ../../solutions/haskell/06-cli/slug.cabal:64:76}}
```

```sh
cabal build all --enable-tests && cabal test all
git add -A && git commit -m "Add slug command-line tool"
```

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify haskell 6
```

</div>

## Going further

- Install it locally from your checkout: `cabal install exe:slug`, then run
  `slug` from anywhere (`~/.local/bin` must be on your `PATH`).
- Shell completions come for free with optparse-applicative: try
  `slug --bash-completion-script "$(which slug)"`.
- Golden tests with [tasty-golden](https://hackage.haskell.org/package/tasty-golden)
  store expected outputs in files, which is handy for long `--help` texts.

# Stage 6 — The CLI & integration tests

<div class="stage-goal">

**Goal:** a `slug` command that follows the [spec's CLI](../spec/slug.md#command-line-interface),
including exit codes, tested end to end by running the real binary.

**Why it matters:** a CLI is an API too. Scripts depend on its output, flags and
exit codes, so they deserve the same care and tests as library functions.

</div>

## Task 6.1 — Name the binary and add dependencies

The package is `slug-cli`, but users should type `slug`. Configure the binary
target, depend on your library by path, and add [`clap`](https://docs.rs/clap)
with its `derive` feature.

- [ ] `cargo build` produces `target/debug/slug`
- [ ] `cargo doc --workspace` gives no "output filename collision" warning

<details class="hint">
<summary>Hint 1</summary>

A `[[bin]]` section with `name = "slug"` and `path = "src/main.rs"`. The binary
and the library now share the name `slug`, so `cargo doc` would try to document
both into the same folder. Set `doc = false` on the binary.

</details>

<details class="solution">
<summary>Solution</summary>

```toml
{{#include ../../solutions/rust/06-cli/crates/slug-cli/Cargo.toml}}
```

(`assert_cmd` and `predicates` are for task 6.3:
`cargo add -p slug-cli --dev assert_cmd predicates`.)

</details>

## Task 6.2 — Implement the CLI

Write `crates/slug-cli/src/main.rs`:

- arguments → one slug from all arguments joined with spaces,
- no arguments → one slug per line of standard input,
- `--sep/-s`, `--max/-m`, `--keep-case/-k`, `--help`, `--version`,
- an invalid separator is a **usage error**: message on stderr, exit code 2,
- other errors (I/O): message on stderr, exit code 1. A closed pipe
  (`slug < big.txt | head -1`) is not an error.

- [ ] `slug "Hello, World!"` prints `hello-world`
- [ ] `printf 'a b\nc d\n' | slug` prints two slugs
- [ ] `slug --sep x foo; echo $?` prints an error and `2`

<details class="hint">
<summary>Hint 1 — clap derive</summary>

```rust,ignore
#[derive(Parser)]
#[command(version, about)]   // version comes from Cargo.toml
struct Cli {
    /// Text to slugify          ← doc comments become --help text
    text: Vec<String>,
    #[arg(short, long)]
    keep_case: bool,
}
```

</details>

<details class="hint">
<summary>Hint 2 — validate with the library, not twice</summary>

Don't re-implement the "ASCII punctuation" rule in the CLI. Give the argument a
`value_parser` function that calls `Options::new().separator(c)` and maps the
error to a `String`. clap then reports it as a usage error and exits with code 2
automatically.

</details>

<details class="hint">
<summary>Hint 3 — exit codes and broken pipes</summary>

Return `std::process::ExitCode` from `main`. Put the I/O in a
`fn run(...) -> io::Result<()>`, and in `main` match the error kind:
`io::ErrorKind::BrokenPipe` → success, anything else → print and
`ExitCode::FAILURE`. Lock stdout once (`io::stdout().lock()`) instead of
calling `println!` per line.

</details>

<details class="solution">
<summary>Solution</summary>

```rust,ignore
{{#include ../../solutions/rust/06-cli/crates/slug-cli/src/main.rs}}
```

</details>

## Task 6.3 — Test the binary end to end

Write `crates/slug-cli/tests/cli.rs` using
[`assert_cmd`](https://docs.rs/assert_cmd) (runs your binary) and
[`predicates`](https://docs.rs/predicates) (flexible assertions). Cover:
arguments, multiple arguments, stdin, options, both kinds of invalid separator,
and `--version`.

Don't re-test every spec vector here. The library tests do that. Test what the
CLI adds: argument parsing, I/O, and exit codes.

- [ ] `cargo test -p slug-cli` passes

<details class="hint">
<summary>Hint 1</summary>

```rust,ignore
Command::cargo_bin("slug").unwrap()
    .write_stdin("a b\n")
    .assert()
    .success()
    .stdout("a-b\n");
```

`.code(2)` and `.stderr(predicate::str::contains("…"))` check failures.

</details>

<details class="hint">
<summary>Hint 2 — a surprising failure</summary>

`slug --sep -- text` doesn't test a two-character separator: `--` means "end
of options" to almost every CLI parser. Write `--sep=ab` instead.

</details>

<details class="solution">
<summary>Solution</summary>

```rust,ignore
{{#include ../../solutions/rust/06-cli/crates/slug-cli/tests/cli.rs}}
```

```sh
cargo test --workspace
git add -A && git commit -m "Add slug command-line tool"
```

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify rust 6
```

</div>

## Going further

- Install it locally from your checkout: `cargo install --path crates/slug-cli`,
  then run `slug` from anywhere.
- Shell completions: [`clap_complete`](https://docs.rs/clap_complete) can generate
  them for bash, zsh, fish and more.
- Snapshot testing with [`trycmd`](https://docs.rs/trycmd): write example sessions
  as Markdown and have them verified.

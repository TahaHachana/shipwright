# Stage 6 — The CLI & integration tests

<div class="stage-goal">

**Goal:** a `slug` command that follows the [spec's CLI](../spec/slug.md#command-line-interface),
including exit codes, with its arguments described as an F# type, tested both
in-process and as a real process.

**Why it matters:** a CLI is an API too. Scripts depend on its output, options
and exit codes. Structuring the program so it can be called from tests is what
makes those promises checkable.

</div>

## Task 6.1 — Arguments as a type

Add [Argu](https://fsprojects.github.io/Argu/) to the CLI project and describe the
command line as a discriminated union: `--sep/-s`, `--max/-m`, `--keep-case/-k`,
`--version/-V`, and the text as the main (positional) argument. Argu generates
`--help` from it.

- [ ] `dotnet run --project src/Slug.Cli -- --help` lists every option

<details class="hint">
<summary>Hint 1</summary>

Each union case is an option: `Keep_Case` becomes `--keep-case`,
`[<AltCommandLine("-s")>]` adds a short name, `[<MainCommand>]` marks the
positional argument, and `IArgParserTemplate.Usage` gives each its help text.
Argu only adds `--help` by default; `[<HelpFlags("--help", "-h")>]` on the type
adds `-h`.

</details>

## Task 6.2 — A testable program

Write `run argv stdin stdout stderr : int` containing the whole program, and make
`main` call it with the console streams. Then:

- text arguments → one slug from all of them joined with spaces,
- no text → one slug per line of standard input,
- validate options through the **library** (`Options.withSeparator`…),
- `--help` → exit 0; any usage error (bad option, bad value, invalid separator,
  negative `--max`) → message on stderr, exit **2**; I/O error → exit 1.

- [ ] `dotnet run --project src/Slug.Cli -- --sep x foo; echo $?` prints an error and `2`
- [ ] `dotnet run --project src/Slug.Cli -- --nope; echo $?` prints an error and `2`

<details class="hint">
<summary>Hint 1 — Argu errors</summary>

`parser.ParseCommandLine(argv, raiseOnUsage = true)` throws `ArguParseException`
for errors *and* for `--help`. Tell them apart with
`e.ErrorCode = ErrorCode.HelpText`. F# can't pattern-match on exceptions inside
`match`, so wrap the call in `try … with` and return a `Result`.

</details>

<details class="hint">
<summary>Hint 2 — the main command swallows everything</summary>

Try `--nope` before you write a test for it: Argu's `MainCommand` accepts
*any* token, so a misspelled option is silently slugified (`nope`). Reject
text tokens that start with `-` yourself. Users can still pipe such text through
stdin.

</details>

<details class="hint">
<summary>Hint 3 — closed pipes</summary>

`slug < big.txt | head -1` closes our stdout early. Unlike Python, .NET's console
stream ignores the broken pipe on Unix, so there's nothing to handle. Do test it.

</details>

<details class="solution">
<summary>Solution</summary>

`src/Slug.Cli/Program.fs`:

```fsharp
{{#include ../../solutions/fsharp/06-cli/src/Slug.Cli/Program.fs}}
```

The version comes from the assembly's `InformationalVersion`, set from
`<Version>` in `Directory.Build.props`. The SDK appends the git commit (`+abc123…`)
when building inside a repository.

</details>

## Task 6.3 — Test it

Reference the CLI project from the test project and add `CliTests.fs`:

1. call `run` **in-process** with `StringReader`/`StringWriter`: outputs, every
   usage error, `--help`, `--version`,
2. run the real program **once as a process** (`dotnet Slug.Cli.dll …`) and check
   its exit code.

- [ ] `dotnet test` passes

<details class="solution">
<summary>Solution</summary>

`tests/Slug.Tests/CliTests.fs`:

```fsharp
{{#include ../../solutions/fsharp/06-cli/tests/Slug.Tests/CliTests.fs}}
```

```sh
dotnet test
git add -A && git commit -m "Add slug command-line tool"
```

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify fsharp 6
```

</div>

## Going further

- [System.CommandLine](https://learn.microsoft.com/dotnet/standard/commandline/)
  is Microsoft's parser, popular in C#. Compare its API with Argu's.
- Argu can also read options from environment variables or app settings. You'll
  use that in stage 12.

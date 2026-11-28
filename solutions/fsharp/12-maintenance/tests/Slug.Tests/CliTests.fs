module CliTests

open System
open System.Diagnostics
open System.IO
open Xunit

/// Call the CLI in-process with the given environment and return
/// (exit code, stdout, stderr). Tests never see the developer's real
/// environment variables.
let private runSlugEnv (env: (string * string) list) (stdin: string) (args: string list) =
    use out = new StringWriter()
    use err = new StringWriter()
    let config = Argu.ConfigurationReader.FromDictionary(dict env)

    let code =
        Slug.Cli.Program.run (List.toArray args) config (new StringReader(stdin)) out err

    code, out.ToString().Replace("\r\n", "\n"), err.ToString()

let private runSlug = runSlugEnv []

[<Theory>]
[<InlineData("", "Hello, World!", "hello-world\n")>]
[<InlineData("", "Hello|big|World", "hello-big-world\n")>]
[<InlineData("First Post\nCrème Brûlée\n\n", "", "first-post\ncreme-brulee\n\n")>]
[<InlineData("", "--sep|_|--max|9|--keep-case|One Two Three", "One_Two\n")>]
[<InlineData("", "-s|.|-m|7|one two three", "one.two\n")>]
let ``prints slugs`` (stdin: string, args: string, expected: string) =
    let argv = if args = "" then [] else args.Split('|') |> List.ofArray
    Assert.Equal((0, expected, ""), runSlug stdin argv)

[<Theory>]
[<InlineData("--sep|x|text", "invalid separator 'x'")>]
[<InlineData("--sep|ab|text", "--sep")>]
[<InlineData("--max|-1|text", "must not be negative")>]
[<InlineData("--max|ten|text", "--max")>]
[<InlineData("--nope", "--nope")>]
let ``usage errors exit with 2`` (args: string, message: string) =
    let code, out, err = runSlug "" (args.Split('|') |> List.ofArray)
    Assert.Equal(2, code)
    Assert.Equal("", out)
    Assert.Contains(message, err)

[<Fact>]
let ``environment variables set defaults`` () =
    let env = [ "SLUG_SEP", "_"; "SLUG_MAX", "9" ]
    Assert.Equal((0, "one_two\n", ""), runSlugEnv env "" [ "one two three" ])

[<Fact>]
let ``options override the environment`` () =
    let env = [ "SLUG_SEP", "_"; "SLUG_MAX", "9" ]
    Assert.Equal((0, "one.two.three\n", ""), runSlugEnv env "" [ "-s"; "."; "-m"; "20"; "one two three" ])

[<Theory>]
[<InlineData("SLUG_SEP", "x")>]
[<InlineData("SLUG_SEP", "ab")>]
[<InlineData("SLUG_MAX", "ten")>]
let ``invalid environment exits with 2`` (variable: string, value: string) =
    let code, _, _ = runSlugEnv [ variable, value ] "" [ "text" ]
    Assert.Equal(2, code)

[<Fact>]
let ``help exits with 0`` () =
    let code, out, _ = runSlug "" [ "--help" ]
    Assert.Equal(0, code)
    Assert.Contains("USAGE: slug", out)

[<Fact>]
let ``version prints the version`` () =
    let code, out, _ = runSlug "" [ "--version" ]
    Assert.Equal(0, code)
    Assert.StartsWith("slug 0.", out)

/// Run the real program in a new process, as a user would.
[<Fact>]
let ``the real program exits with 2 on a usage error`` () =
    let dll = Path.Combine(AppContext.BaseDirectory, "Slug.Cli.dll")
    let info = ProcessStartInfo("dotnet", $"\"{dll}\" --sep x text")
    info.RedirectStandardError <- true
    info.Environment.Remove "SLUG_SEP" |> ignore
    use proc = Process.Start info
    proc.WaitForExit()
    Assert.Equal(2, proc.ExitCode)

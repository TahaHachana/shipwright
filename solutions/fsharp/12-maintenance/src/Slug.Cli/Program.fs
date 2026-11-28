/// The `slug` command-line tool.
module Slug.Cli.Program

open System
open System.IO
open System.Reflection
open Argu

/// The command line, as a type: Argu derives parsing and --help from it.
[<HelpFlags("--help", "-h")>]
type Argument =
    | [<AltCommandLine("-s"); CustomAppSettings("SLUG_SEP")>] Sep of char: char
    | [<AltCommandLine("-m"); CustomAppSettings("SLUG_MAX")>] Max of n: int
    | [<AltCommandLine("-k")>] Keep_Case
    | [<AltCommandLine("-V")>] Version
    | [<MainCommand>] Text of text: string list

    interface IArgParserTemplate with
        member this.Usage =
            match this with
            | Sep _ -> "separator between words, an ASCII punctuation character (default: -, or $SLUG_SEP)."
            | Max _ -> "maximum slug length, cut at a word boundary when possible (default: $SLUG_MAX)."
            | Keep_Case -> "keep the original letter case."
            | Version -> "print the version and exit."
            | Text _ -> "text to slugify; several are joined with spaces. Without any, each line of stdin is slugified."

let private version () =
    Assembly.GetExecutingAssembly().GetCustomAttribute<AssemblyInformationalVersionAttribute>().InformationalVersion

/// Turn the parsed arguments into library options, or a message for stderr.
let private options (args: ParseResults<Argument>) =
    let withSeparator opts =
        match args.TryGetResult Sep with
        | Some sep -> opts |> Slug.Options.withSeparator sep
        | None -> Ok opts

    let withMax opts =
        match args.TryGetResult Max with
        | Some n -> opts |> Slug.Options.withMaxLength n
        | None -> Ok opts

    Slug.Options.defaults
    |> Slug.Options.withKeepCase (args.Contains Keep_Case)
    |> withSeparator
    |> Result.bind withMax
    |> Result.mapError (function
        | Slug.InvalidSeparator sep -> $"invalid separator '%c{sep}': expected an ASCII punctuation character"
        | Slug.NegativeMaxLength n -> $"invalid maximum length %d{n}: must not be negative")

/// Slugify the text arguments, or each line of stdin when there are none.
let private slugifyInput (opts: Slug.Options) (words: string list) (stdin: TextReader) (stdout: TextWriter) =
    if not words.IsEmpty then
        stdout.WriteLine(Slug.slugifyWith opts (String.Join(" ", words)))
    else
        let mutable line = stdin.ReadLine()

        while not (isNull line) do
            stdout.WriteLine(Slug.slugifyWith opts line)
            line <- stdin.ReadLine()

    stdout.Flush()

/// The whole program, with its inputs and outputs passed in so tests can call
/// it directly. `config` supplies defaults for options marked
/// CustomAppSettings (SLUG_SEP, SLUG_MAX); the command line overrides them.
/// Returns the exit code.
let run
    (argv: string array)
    (config: IConfigurationReader)
    (stdin: TextReader)
    (stdout: TextWriter)
    (stderr: TextWriter)
    : int =
    let parser = ArgumentParser.Create<Argument>(programName = "slug")

    let parsed =
        try
            Ok(parser.Parse(argv, configurationReader = config, raiseOnUsage = true))
        with :? ArguParseException as e ->
            Error e

    match parsed with
    | Error e when e.ErrorCode = ErrorCode.HelpText ->
        stdout.WriteLine e.Message
        0
    | Error e ->
        stderr.WriteLine e.Message
        2
    | Ok args when
        args.GetResult(Text, defaultValue = [])
        |> List.exists (fun w -> w.StartsWith '-')
        ->
        // Argu's MainCommand accepts anything, including misspelled options.
        let word = args.GetResult Text |> List.find (fun w -> w.StartsWith '-')
        stderr.WriteLine $"slug: unrecognized option '{word}' (text starting with '-' can be piped through stdin)"
        2
    | Ok args when args.Contains Version ->
        stdout.WriteLine $"slug {version ()}"
        0
    | Ok args ->
        match options args with
        | Error message ->
            stderr.WriteLine $"slug: {message}"
            2
        | Ok opts ->
            try
                slugifyInput opts (args.GetResult(Text, defaultValue = [])) stdin stdout
                0
            with :? IOException as e ->
                stderr.WriteLine $"slug: {e.Message}"
                1

[<EntryPoint>]
let main argv =
    run argv (ConfigurationReader.FromEnvironmentVariables()) Console.In Console.Out Console.Error

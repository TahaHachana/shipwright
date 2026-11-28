module Slug

open System
open System.Text.RegularExpressions
open AnyAscii

type SlugError =
    | InvalidSeparator of separator: char
    | NegativeMaxLength of maxLength: int

[<Sealed>]
type Options internal (separator: char, maxLength: int option, keepCase: bool) =
    member _.Separator = separator
    member _.MaxLength = maxLength
    member _.KeepCase = keepCase

let private asciiPunctuation = "!\"#$%&'()*+,-./:;<=>?@[\\]^_`{|}~"

[<RequireQualifiedAccess>]
module Options =
    let defaults = Options('-', None, false)

    let withSeparator separator (options: Options) =
        if asciiPunctuation.Contains(separator: char) then
            Ok(Options(separator, options.MaxLength, options.KeepCase))
        else
            Error(InvalidSeparator separator)

    let withMaxLength maxLength (options: Options) =
        if maxLength < 0 then
            Error(NegativeMaxLength maxLength)
        else
            Ok(Options(options.Separator, Some maxLength, options.KeepCase))

    let withKeepCase keepCase (options: Options) =
        Options(options.Separator, options.MaxLength, keepCase)

// The spec's "word": a run of ASCII letters and digits (not \w, which is Unicode-aware).
let private word = Regex("[A-Za-z0-9]+", RegexOptions.Compiled)

// The slug only ever contains ASCII, so string indices are characters.
let internal truncate maxLength (separator: char) (slug: string) =
    if slug.Length <= maxLength then
        slug
    elif slug[maxLength] = separator then
        slug.Substring(0, maxLength)
    else
        let head = slug.Substring(0, maxLength)

        match head.LastIndexOf separator with
        | -1 -> head
        | i -> head.Substring(0, i)

[<CompiledName("SlugifyWith")>]
let slugifyWith (options: Options) (text: string) =
    let words = word.Matches(text.Transliterate()) |> Seq.map _.Value
    let slug = String.Join(options.Separator, words)
    let slug = if options.KeepCase then slug else slug.ToLowerInvariant()

    match options.MaxLength with
    | Some maxLength -> truncate maxLength options.Separator slug
    | None -> slug

[<CompiledName("Slugify")>]
let slugify text = slugifyWith Options.defaults text

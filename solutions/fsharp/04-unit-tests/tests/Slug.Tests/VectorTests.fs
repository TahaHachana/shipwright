/// Runs the shared test vectors from the Shipwright spec against the public API.
module VectorTests

open System
open System.IO
open System.Text.Json
open Xunit

let private vectors =
    let path = Path.Combine(AppContext.BaseDirectory, "data", "vectors.json")
    JsonDocument.Parse(File.ReadAllText path).RootElement

let private tryProperty (name: string) (element: JsonElement) =
    match element.TryGetProperty name with
    | true, value -> Some value
    | _ -> None

let private buildOptions (case: JsonElement) =
    let options = tryProperty "options" case

    let get name =
        options |> Option.bind (tryProperty name)

    let withSeparator opts =
        match get "separator" with
        | Some sep -> opts |> Slug.Options.withSeparator (sep.GetString()[0])
        | None -> Ok opts

    let withMaxLength opts =
        match get "max_len" with
        | Some n -> opts |> Slug.Options.withMaxLength (n.GetInt32())
        | None -> Ok opts

    let keepCase = get "keep_case" |> Option.exists _.GetBoolean()

    Slug.Options.defaults
    |> Slug.Options.withKeepCase keepCase
    |> withSeparator
    |> Result.bind withMaxLength

let private isUnicode (case: JsonElement) =
    tryProperty "unicode" case |> Option.exists _.GetBoolean()

/// One row per case; the name comes first so it shows up in test results.
let cases: obj array seq =
    vectors.GetProperty("cases").EnumerateArray()
    |> Seq.filter (isUnicode >> not) // transliteration arrives in stage 5
    |> Seq.map (fun case -> [| case.GetProperty("name").GetString(); box case |])

[<Theory>]
[<MemberData(nameof cases)>]
let ``spec vector`` (name: string, case: JsonElement) =
    match buildOptions case with
    | Error err -> failwithf "%s: options rejected: %A" name err
    | Ok options ->
        let input = case.GetProperty("input").GetString()
        Assert.Equal(case.GetProperty("expected").GetString(), Slug.slugifyWith options input)

[<Fact>]
let ``spec invalid separators are rejected`` () =
    for sep in vectors.GetProperty("invalid_separators").EnumerateArray() do
        let separator = sep.GetString()[0]

        match Slug.Options.defaults |> Slug.Options.withSeparator separator with
        | Error(Slug.InvalidSeparator _) -> ()
        | other -> failwithf "separator %A: expected InvalidSeparator, got %A" separator other

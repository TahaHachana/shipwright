// Shipwright probe: runs the official spec vectors against the reader's library.
// Built in a temporary project that references their src/Slug project.
open System
open System.IO
open System.Text.Json

let root =
    JsonDocument.Parse(File.ReadAllText(Environment.GetEnvironmentVariable "SHIPWRIGHT_VECTORS")).RootElement

let unicode = Environment.GetEnvironmentVariable "SHIPWRIGHT_UNICODE" = "1"
let mutable failures = 0
let mutable total = 0

let check ok (message: string) =
    total <- total + 1

    if not ok then
        failures <- failures + 1
        printfn "%s" message

let tryProp (name: string) (e: JsonElement) =
    match e.TryGetProperty name with
    | true, v -> Some v
    | _ -> None

check (Slug.slugify "Hello World" = Slug.slugifyWith Slug.Options.defaults "Hello World") "slugify differs from slugifyWith Options.defaults"

for case in root.GetProperty("cases").EnumerateArray() do
    let isUnicode = tryProp "unicode" case |> Option.exists _.GetBoolean()

    if unicode || not isUnicode then
        let name = case.GetProperty("name").GetString()
        let opts = tryProp "options" case
        let get key = opts |> Option.bind (tryProp key)

        let options =
            Slug.Options.defaults
            |> Slug.Options.withKeepCase (get "keep_case" |> Option.exists _.GetBoolean())
            |> fun o ->
                match get "separator" with
                | Some s -> Slug.Options.withSeparator (s.GetString()[0]) o
                | None -> Ok o
            |> Result.bind (fun o ->
                match get "max_len" with
                | Some n -> Slug.Options.withMaxLength (n.GetInt32()) o
                | None -> Ok o)

        match options with
        | Error e -> check false $"{name}: options rejected: %A{e}"
        | Ok o ->
            let input = case.GetProperty("input").GetString()
            let expected = case.GetProperty("expected").GetString()
            let got = Slug.slugifyWith o input
            check (got = expected) $"{name}: input %A{input} gave %A{got}, expected %A{expected}"

for sep in root.GetProperty("invalid_separators").EnumerateArray() do
    let c = sep.GetString()[0]

    match Slug.Options.withSeparator c Slug.Options.defaults with
    | Error(Slug.InvalidSeparator _) -> check true ""
    | other -> check false $"separator %A{c} gave %A{other}, expected Error (InvalidSeparator _)"

check (Slug.Options.withMaxLength -1 Slug.Options.defaults |> Result.isError) "a negative max length must be rejected"

if failures > 0 then
    printfn "%d of %d spec checks failed" failures total
    exit 1

printfn "%d spec checks passed" total

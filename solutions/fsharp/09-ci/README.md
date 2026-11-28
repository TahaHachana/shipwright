# slug

[![CI](https://github.com/your-user/slug/actions/workflows/ci.yml/badge.svg)](https://github.com/your-user/slug/actions/workflows/ci.yml)

Turn any text into a clean, URL-friendly slug — as a .NET library (F# or C#) or a command-line tool.

```text
"Crème Brûlée: a recipe!"  ->  creme-brulee-a-recipe
```

## Use the CLI

Until the first release, build it from source (needs the [.NET 10 SDK](https://dot.net)):

```sh
git clone https://github.com/your-user/slug && cd slug
dotnet run --project src/Slug.Cli -- "Hello, World!"
```

```console
$ slug "Hello, World!"
hello-world
$ slug --sep _ --max 9 "one two three"
one_two
$ printf 'First post\nSecond post\n' | slug
first-post
second-post
```

Run `slug --help` for all options.

## Use the library

From F#:

```fsharp
Slug.slugify "Crème Brûlée" // "creme-brulee"

Slug.Options.defaults
|> Slug.Options.withSeparator '_'
|> Result.bind (Slug.Options.withMaxLength 9)
|> Result.map (fun options -> Slug.slugifyWith options "one two three")
// Ok "one_two"
```

From C#:

```csharp
Console.WriteLine(Slug.Slugify("Crème Brûlée")); // creme-brulee
```

Invalid options are reported as `Error (InvalidSeparator c)` or
`Error (NegativeMaxLength n)`, never as exceptions.

## Supported platforms

.NET 10 or later, on any OS. The library depends on FSharp.Core 8.0.400 or
later. Changes to either are announced in the [changelog](CHANGELOG.md).

## Contributing

Contributions are welcome! Please read [CONTRIBUTING.md](CONTRIBUTING.md) first.
Everyone taking part is expected to follow the [Code of Conduct](CODE_OF_CONDUCT.md).
To report a security problem, see [SECURITY.md](SECURITY.md).

## License

[MIT](LICENSE)

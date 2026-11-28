module SlugTests

open Xunit

let private expectOk result =
    match result with
    | Ok value -> value
    | Error err -> failwithf "expected Ok, got %A" err

[<Fact>]
let ``default separator is a dash`` () = Assert.Equal("a-b", Slug.slugify "a b")

[<Theory>]
[<InlineData('-')>]
[<InlineData('_')>]
[<InlineData('.')>]
[<InlineData('~')>]
[<InlineData('+')>]
let ``accepts ASCII punctuation separators`` (separator: char) =
    let options =
        Slug.Options.defaults |> Slug.Options.withSeparator separator |> expectOk

    Assert.Equal(separator, options.Separator)

[<Fact>]
let ``rejects other separators`` () =
    let result = Slug.Options.defaults |> Slug.Options.withSeparator 'x'
    Assert.Equal(Error(Slug.InvalidSeparator 'x'), result |> Result.map ignore)

[<Fact>]
let ``rejects a negative maximum length`` () =
    let result = Slug.Options.defaults |> Slug.Options.withMaxLength -1
    Assert.Equal(Error(Slug.NegativeMaxLength -1), result |> Result.map ignore)

[<Fact>]
let ``non-ASCII letters act as separators`` () =
    // Until we add transliteration, anything outside ASCII splits words.
    Assert.Equal("caf-au-lait", Slug.slugify "café au lait")

[<Theory>]
[<InlineData("hello-world", 11, "hello-world")>]
[<InlineData("hello-world", 5, "hello")>]
[<InlineData("hello-world", 6, "hello")>]
[<InlineData("hello-world", 8, "hello")>]
[<InlineData("hello", 3, "hel")>]
[<InlineData("hello", 0, "")>]
[<InlineData("", 3, "")>]
let ``truncate prefers word boundaries`` (slug: string, maxLength: int, expected: string) =
    Assert.Equal(expected, Slug.truncate maxLength '-' slug)

/// Turn arbitrary text into clean, URL-friendly slugs.
///
/// <example>
/// <code>
/// Slug.slugify "Hello, World!"   // "hello-world"
/// </code>
/// </example>
module Slug

/// Why options were rejected.
type SlugError =
    /// The separator is not an ASCII punctuation character.
    | InvalidSeparator of separator: char
    /// The maximum length is negative.
    | NegativeMaxLength of maxLength: int

/// Settings for <see cref="M:Slug.slugifyWith"/>. Start from <c>Options.defaults</c>;
/// the functions of the <c>Options</c> module are the only way to change them,
/// so an <c>Options</c> value is always valid.
[<Sealed>]
type Options =
    /// Placed between words.
    member Separator: char
    /// Maximum slug length, if any.
    member MaxLength: int option
    /// Whether the original letter case is kept.
    member KeepCase: bool

/// Functions that build <see cref="T:Slug.Options"/>.
[<RequireQualifiedAccess>]
module Options =
    /// <c>-</c> separator, no length limit, lowercase output.
    val defaults: Options

    /// Use <paramref name="separator"/> between words. Fails with
    /// <c>InvalidSeparator</c> unless it is ASCII punctuation, such as - _ or .
    val withSeparator: separator: char -> options: Options -> Result<Options, SlugError>

    /// Limit slugs to <paramref name="maxLength"/> characters, cutting at the last
    /// word boundary that fits; a single longer word is cut mid-word.
    /// Fails with <c>NegativeMaxLength</c> for a negative length.
    val withMaxLength: maxLength: int -> options: Options -> Result<Options, SlugError>

    /// Keep the original letter case instead of lowercasing.
    val withKeepCase: keepCase: bool -> options: Options -> Options

/// Slugify <paramref name="text"/> with the default options.
[<CompiledName("Slugify")>]
val slugify: text: string -> string

/// Slugify <paramref name="text"/> with custom options. The text is first
/// transliterated to ASCII ("Crème" becomes "Creme"). Then every run of
/// characters that are not ASCII letters or digits becomes a single separator,
/// and separators at both ends are removed.
[<CompiledName("SlugifyWith")>]
val slugifyWith: options: Options -> text: string -> string

/// Cut a slug to at most maxLength characters, preferring a word boundary.
/// Internal: visible to the test project only.
val internal truncate: maxLength: int -> separator: char -> slug: string -> string

//! Turn arbitrary text into clean, URL-friendly slugs.
//!
//! ```
//! assert_eq!(slug::slugify("Hello, World!"), "hello-world");
//! ```
//!
//! Use [`Options`] with [`slugify_with`] to change the separator, limit the
//! length or keep the original letter case.
#![deny(missing_docs)]

use std::fmt;

/// Settings that control how [`slugify_with`] builds a slug.
///
/// Start from [`Options::new`] (or [`Options::default`]) and chain the
/// builder methods you need:
///
/// ```
/// use slug::{Options, slugify_with};
///
/// let options = Options::new().separator('_')?.max_len(8);
/// assert_eq!(slugify_with("Hello big world", &options), "hello");
/// # Ok::<(), slug::InvalidSeparator>(())
/// ```
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Options {
    separator: char,
    max_len: Option<usize>,
    keep_case: bool,
}

impl Default for Options {
    fn default() -> Self {
        Self {
            separator: '-',
            max_len: None,
            keep_case: false,
        }
    }
}

impl Options {
    /// Default options: `-` separator, no length limit, lowercase output.
    pub fn new() -> Self {
        Self::default()
    }

    /// Put `separator` between words instead of `-`.
    ///
    /// # Errors
    ///
    /// Returns [`InvalidSeparator`] unless `separator` is an ASCII
    /// punctuation character such as `-`, `_` or `.`.
    pub fn separator(mut self, separator: char) -> Result<Self, InvalidSeparator> {
        if !separator.is_ascii_punctuation() {
            return Err(InvalidSeparator(separator));
        }
        self.separator = separator;
        Ok(self)
    }

    /// Limit the slug to at most `max_len` characters.
    ///
    /// The slug is cut at the last word boundary that fits. A single word
    /// longer than `max_len` is cut mid-word.
    #[must_use]
    pub fn max_len(mut self, max_len: usize) -> Self {
        self.max_len = Some(max_len);
        self
    }

    /// Keep the original letter case instead of lowercasing.
    #[must_use]
    pub fn keep_case(mut self, keep_case: bool) -> Self {
        self.keep_case = keep_case;
        self
    }
}

/// Error returned by [`Options::separator`] for a character that is not
/// ASCII punctuation.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct InvalidSeparator(char);

impl InvalidSeparator {
    /// The rejected character.
    pub fn separator(&self) -> char {
        self.0
    }
}

impl fmt::Display for InvalidSeparator {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        write!(
            f,
            "invalid separator {:?}: expected an ASCII punctuation character",
            self.0
        )
    }
}

impl std::error::Error for InvalidSeparator {}

/// Slugify `text` with the default [`Options`].
///
/// ```
/// assert_eq!(slug::slugify("  Rust 2024 -- Edition! "), "rust-2024-edition");
/// ```
pub fn slugify(text: &str) -> String {
    slugify_with(text, &Options::default())
}

/// Slugify `text` with custom [`Options`].
///
/// The text is first transliterated to ASCII (`"Crème"` becomes `"Creme"`).
/// Then every run of characters that are not ASCII letters or digits becomes
/// a single separator, and separators at both ends are removed.
///
/// ```
/// assert_eq!(slug::slugify("Crème Brûlée"), "creme-brulee");
/// ```
pub fn slugify_with(text: &str, options: &Options) -> String {
    let ascii = deunicode::deunicode(text);
    let mut slug = String::with_capacity(ascii.len());
    let mut pending_separator = false;

    for c in ascii.chars() {
        if c.is_ascii_alphanumeric() {
            if pending_separator && !slug.is_empty() {
                slug.push(options.separator);
            }
            pending_separator = false;
            slug.push(if options.keep_case {
                c
            } else {
                c.to_ascii_lowercase()
            });
        } else {
            pending_separator = true;
        }
    }

    match options.max_len {
        Some(max_len) => truncate(&slug, max_len, options.separator).to_owned(),
        None => slug,
    }
}

/// Cut `slug` to at most `max_len` bytes, preferring a word boundary.
///
/// `slug` only ever contains ASCII, so every byte index is a char boundary.
fn truncate(slug: &str, max_len: usize, separator: char) -> &str {
    if slug.len() <= max_len {
        return slug;
    }
    let head = &slug[..max_len];
    if slug[max_len..].starts_with(separator) {
        return head;
    }
    match head.rfind(separator) {
        Some(end) => &head[..end],
        None => head,
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn default_separator_is_dash() {
        assert_eq!(slugify("a b"), "a-b");
    }

    #[test]
    fn accepts_ascii_punctuation_separators() {
        for sep in ['-', '_', '.', '~', '+'] {
            assert!(
                Options::new().separator(sep).is_ok(),
                "{sep:?} should be accepted"
            );
        }
    }

    #[test]
    fn rejects_other_separators() {
        let err = Options::new().separator('x').unwrap_err();
        assert_eq!(err.separator(), 'x');
        assert!(err.to_string().contains("'x'"));
    }

    #[test]
    fn transliterates_non_ascii_letters() {
        assert_eq!(slugify("caf\u{e9} au lait"), "cafe-au-lait");
    }

    // `truncate` is private, so only a unit test can exercise it directly.
    #[test]
    fn truncate_cases() {
        let cases = [
            ("hello-world", 11, "hello-world"),
            ("hello-world", 5, "hello"),
            ("hello-world", 6, "hello"),
            ("hello-world", 8, "hello"),
            ("hello", 3, "hel"),
            ("hello", 0, ""),
            ("", 3, ""),
        ];
        for (slug, max_len, expected) in cases {
            assert_eq!(
                truncate(slug, max_len, '-'),
                expected,
                "truncate({slug:?}, {max_len})"
            );
        }
    }
}

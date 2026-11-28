//! Runs the shared test vectors from the Shipwright spec against the library.

use serde::Deserialize;
use slug::{Options, slugify_with};

#[derive(Deserialize)]
struct Vectors {
    cases: Vec<Case>,
    invalid_separators: Vec<String>,
}

#[derive(Deserialize)]
struct Case {
    name: String,
    input: String,
    #[serde(default)]
    options: CaseOptions,
    expected: String,
    #[serde(default)]
    unicode: bool,
}

#[derive(Deserialize, Default)]
struct CaseOptions {
    separator: Option<String>,
    max_len: Option<usize>,
    #[serde(default)]
    keep_case: bool,
}

fn load() -> Vectors {
    serde_json::from_str(include_str!("data/vectors.json")).expect("vectors.json is valid")
}

fn single_char(s: &str) -> char {
    let mut chars = s.chars();
    match (chars.next(), chars.next()) {
        (Some(c), None) => c,
        _ => panic!("separator {s:?} is not a single character"),
    }
}

fn build_options(o: &CaseOptions) -> Options {
    let mut options = Options::new().keep_case(o.keep_case);
    if let Some(sep) = &o.separator {
        options = options
            .separator(single_char(sep))
            .expect("valid separator");
    }
    if let Some(max_len) = o.max_len {
        options = options.max_len(max_len);
    }
    options
}

#[test]
fn spec_vectors() {
    let mut failures = Vec::new();
    // Transliteration arrives in stage 5; skip the Unicode cases until then.
    for case in load().cases.iter().filter(|c| !c.unicode) {
        let actual = slugify_with(&case.input, &build_options(&case.options));
        if actual != case.expected {
            failures.push(format!(
                "{}: slugify({:?}) = {actual:?}, expected {:?}",
                case.name, case.input, case.expected
            ));
        }
    }
    assert!(failures.is_empty(), "\n{}", failures.join("\n"));
}

#[test]
fn spec_invalid_separators() {
    for sep in load().invalid_separators {
        let c = single_char(&sep);
        assert!(
            Options::new().separator(c).is_err(),
            "{c:?} should be rejected"
        );
    }
}

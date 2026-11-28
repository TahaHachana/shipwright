//! Shipwright probe: runs the official spec vectors against the reader's library.
//! Built in a temporary crate that depends on `crates/slug` by path.

use std::process::ExitCode;

use serde::Deserialize;
use slug::{Options, slugify, slugify_with};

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

fn one_char(s: &str) -> char {
    s.chars().next().expect("non-empty separator")
}

fn main() -> ExitCode {
    let path = std::env::var("SHIPWRIGHT_VECTORS").expect("SHIPWRIGHT_VECTORS is set");
    let unicode = std::env::var("SHIPWRIGHT_UNICODE").as_deref() == Ok("1");
    let text = std::fs::read_to_string(&path).expect("vectors.json is readable");
    let vectors: Vectors = serde_json::from_str(&text).expect("vectors.json is valid");

    let mut failures = 0;
    let mut total = 0;

    // The simple API must agree with the default options.
    total += 1;
    if slugify("Hello World") != slugify_with("Hello World", &Options::default()) {
        failures += 1;
        println!("slugify(text) differs from slugify_with(text, &Options::default())");
    }

    for case in vectors.cases.iter().filter(|c| unicode || !c.unicode) {
        total += 1;
        let mut options = Options::new().keep_case(case.options.keep_case);
        if let Some(sep) = &case.options.separator {
            options = options.separator(one_char(sep)).expect("valid separator");
        }
        if let Some(max_len) = case.options.max_len {
            options = options.max_len(max_len);
        }
        let actual = slugify_with(&case.input, &options);
        if actual != case.expected {
            failures += 1;
            println!(
                "{}: input {:?} gave {actual:?}, expected {:?}",
                case.name, case.input, case.expected
            );
        }
    }

    for sep in &vectors.invalid_separators {
        total += 1;
        if Options::new().separator(one_char(sep)).is_ok() {
            failures += 1;
            println!("separator {sep:?} was accepted but must be rejected");
        }
    }

    if failures == 0 {
        println!("{total} spec checks passed");
        ExitCode::SUCCESS
    } else {
        println!("{failures} of {total} spec checks failed");
        ExitCode::FAILURE
    }
}

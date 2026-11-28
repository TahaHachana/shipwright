//! The `slug` command-line tool.

use std::io::{self, BufRead, Write};
use std::process::ExitCode;

use clap::Parser;
use slug::{Options, slugify_with};

/// Turn text into clean, URL-friendly slugs.
///
/// With no TEXT, every line read from standard input is slugified.
#[derive(Debug, Parser)]
#[command(version, about)]
struct Cli {
    /// Text to slugify; several words are joined with spaces
    text: Vec<String>,

    /// Character placed between words (ASCII punctuation)
    #[arg(
        short = 's',
        long = "sep",
        value_name = "CHAR",
        default_value = "-",
        env = "SLUG_SEP",
        value_parser = parse_separator
    )]
    options: Options,

    /// Maximum slug length, cut at a word boundary when possible
    #[arg(short, long, value_name = "N", env = "SLUG_MAX")]
    max: Option<usize>,

    /// Keep the original letter case
    #[arg(short, long)]
    keep_case: bool,
}

/// Parse `--sep` straight into library `Options`, so the library decides
/// what a valid separator is and the CLI never duplicates that rule.
fn parse_separator(sep: &str) -> Result<Options, String> {
    let mut chars = sep.chars();
    match (chars.next(), chars.next()) {
        (Some(c), None) => Options::new().separator(c).map_err(|e| e.to_string()),
        _ => Err("expected exactly one character".to_owned()),
    }
}

fn main() -> ExitCode {
    let cli = Cli::parse();
    let mut options = cli.options.keep_case(cli.keep_case);
    if let Some(max) = cli.max {
        options = options.max_len(max);
    }

    match run(&cli.text, &options) {
        Ok(()) => ExitCode::SUCCESS,
        // `slug < big.txt | head` closes our stdout early: not an error.
        Err(e) if e.kind() == io::ErrorKind::BrokenPipe => ExitCode::SUCCESS,
        Err(e) => {
            eprintln!("slug: {e}");
            ExitCode::FAILURE
        }
    }
}

fn run(text: &[String], options: &Options) -> io::Result<()> {
    let mut out = io::stdout().lock();
    if text.is_empty() {
        for line in io::stdin().lock().lines() {
            writeln!(out, "{}", slugify_with(&line?, options))?;
        }
    } else {
        writeln!(out, "{}", slugify_with(&text.join(" "), options))?;
    }
    Ok(())
}

//! End-to-end tests: run the real `slug` binary and check what it prints.

use assert_cmd::Command;
use predicates::prelude::*;

fn slug() -> Command {
    let mut cmd = Command::cargo_bin("slug").expect("binary is built");
    // Don't let the developer's own shell settings leak into the tests.
    cmd.env_remove("SLUG_SEP").env_remove("SLUG_MAX");
    cmd
}

#[test]
fn slugifies_arguments() {
    slug()
        .arg("Hello, World!")
        .assert()
        .success()
        .stdout("hello-world\n");
}

#[test]
fn joins_multiple_arguments() {
    slug()
        .args(["Hello", "big", "World"])
        .assert()
        .success()
        .stdout("hello-big-world\n");
}

#[test]
fn reads_lines_from_stdin() {
    slug()
        .write_stdin("First Post\nCrème Brûlée\n\n")
        .assert()
        .success()
        .stdout("first-post\ncreme-brulee\n\n");
}

#[test]
fn applies_options() {
    slug()
        .args(["--sep", "_", "--max", "9", "--keep-case", "One Two Three"])
        .assert()
        .success()
        .stdout("One_Two\n");
}

#[test]
fn rejects_invalid_separator_with_usage_error() {
    slug()
        .args(["--sep", "x", "text"])
        .assert()
        .code(2)
        .stdout("")
        .stderr(predicate::str::contains("invalid separator"));
}

#[test]
fn rejects_multi_character_separator() {
    slug()
        .args(["--sep=ab", "text"])
        .assert()
        .code(2)
        .stderr(predicate::str::contains("exactly one character"));
}

#[test]
fn prints_version() {
    slug()
        .arg("--version")
        .assert()
        .success()
        .stdout(predicate::str::contains(env!("CARGO_PKG_VERSION")));
}

#[test]
fn reads_defaults_from_environment() {
    slug()
        .env("SLUG_SEP", "_")
        .env("SLUG_MAX", "9")
        .arg("one two three")
        .assert()
        .success()
        .stdout("one_two\n");
}

#[test]
fn flags_override_environment() {
    slug()
        .env("SLUG_SEP", "_")
        .args(["--sep", ".", "one two"])
        .assert()
        .success()
        .stdout("one.two\n");
}

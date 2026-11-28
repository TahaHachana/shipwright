"""Tests for the command-line tool."""

import io
import os
import subprocess
import sys

import pytest

from slug.cli import main


def run(
    capsys: pytest.CaptureFixture[str],
    monkeypatch: pytest.MonkeyPatch,
    *args: str,
    stdin: str = "",
    environ: dict[str, str] | None = None,
) -> tuple[int, str, str]:
    """Call main() in-process and return (exit code, stdout, stderr).

    The environment is empty unless given, so variables set in the
    developer's shell can't affect the tests.
    """
    monkeypatch.setattr(sys, "stdin", io.StringIO(stdin))
    try:
        code = main(list(args), environ or {})
    except SystemExit as exit_:  # argparse exits on --help, --version and errors
        code = exit_.code if isinstance(exit_.code, int) else 1
    out, err = capsys.readouterr()
    return code, out, err


@pytest.mark.parametrize(
    ("args", "stdin", "expected"),
    [
        (["Hello, World!"], "", "hello-world\n"),
        (["Hello", "big", "World"], "", "hello-big-world\n"),
        ([], "First Post\nCrème Brûlée\n\n", "first-post\ncreme-brulee\n\n"),
        (["--sep", "_", "--max", "9", "--keep-case", "One Two Three"], "", "One_Two\n"),
        (["-s", ".", "-m", "7", "one two three"], "", "one.two\n"),
        (["one two three", "--sep", "_"], "", "one_two_three\n"),  # options may come last
    ],
)
def test_output(
    capsys: pytest.CaptureFixture[str],
    monkeypatch: pytest.MonkeyPatch,
    args: list[str],
    stdin: str,
    expected: str,
) -> None:
    assert run(capsys, monkeypatch, *args, stdin=stdin) == (0, expected, "")


@pytest.mark.parametrize(
    ("args", "message"),
    [
        (["--sep", "x", "text"], "invalid separator 'x'"),
        (["--sep=ab", "text"], "invalid separator 'ab'"),
        (["--max", "-1", "text"], "non-negative integer"),
        (["--max", "ten", "text"], "non-negative integer"),
        (["--nope"], "unrecognized arguments"),
    ],
)
def test_usage_errors_exit_2(
    capsys: pytest.CaptureFixture[str],
    monkeypatch: pytest.MonkeyPatch,
    args: list[str],
    message: str,
) -> None:
    code, out, err = run(capsys, monkeypatch, *args)
    assert (code, out) == (2, "")
    assert message in err


def test_environment_defaults(
    capsys: pytest.CaptureFixture[str], monkeypatch: pytest.MonkeyPatch
) -> None:
    env = {"SLUG_SEP": "_", "SLUG_MAX": "9"}
    assert run(capsys, monkeypatch, "one two three", environ=env) == (0, "one_two\n", "")
    # Options on the command line win over the environment.
    assert run(capsys, monkeypatch, "-s", ".", "-m", "20", "one two three", environ=env) == (
        0,
        "one.two.three\n",
        "",
    )


@pytest.mark.parametrize(("variable", "value"), [("SLUG_SEP", "x"), ("SLUG_MAX", "ten")])
def test_invalid_environment_exits_2(
    capsys: pytest.CaptureFixture[str],
    monkeypatch: pytest.MonkeyPatch,
    variable: str,
    value: str,
) -> None:
    code, _, err = run(capsys, monkeypatch, "text", environ={variable: value})
    assert code == 2
    assert variable in err


def test_help(capsys: pytest.CaptureFixture[str], monkeypatch: pytest.MonkeyPatch) -> None:
    code, out, _ = run(capsys, monkeypatch, "--help")
    assert code == 0
    assert "usage: slug" in out


def test_version(capsys: pytest.CaptureFixture[str], monkeypatch: pytest.MonkeyPatch) -> None:
    code, out, _ = run(capsys, monkeypatch, "--version")
    assert code == 0
    assert out.startswith("slug 0.")


def test_python_m_slug() -> None:
    """Run the real program in a new process, as a user would."""
    clean_env = {k: v for k, v in os.environ.items() if k not in {"SLUG_SEP", "SLUG_MAX"}}
    result = subprocess.run(
        [sys.executable, "-m", "slug", "--sep", "x", "text"],
        env=clean_env,
        capture_output=True,
        text=True,
        check=False,
    )
    assert result.returncode == 2
    result = subprocess.run(
        [sys.executable, "-m", "slug"],
        env=clean_env,
        input="Hello World\n",
        capture_output=True,
        text=True,
        check=True,
    )
    assert result.stdout == "hello-world\n"

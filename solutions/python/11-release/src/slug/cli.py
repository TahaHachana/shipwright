"""The ``slug`` command-line tool."""

import argparse
import os
import sys
from collections.abc import Sequence
from importlib.metadata import version

from slug import InvalidSeparatorError, slugify

# The distribution (what pip installs) is not called like the import package.
_DISTRIBUTION = "yourhandle-slug"


def _separator(value: str) -> str:
    """Validate --sep through the library, so the rule lives in one place."""
    try:
        slugify("", separator=value)
    except InvalidSeparatorError as err:
        raise argparse.ArgumentTypeError(str(err)) from None
    return value


def _max_len(value: str) -> int:
    try:
        n = int(value)
    except ValueError:
        n = -1
    if n < 0:
        msg = f"expected a non-negative integer, got {value!r}"
        raise argparse.ArgumentTypeError(msg)
    return n


def _parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        prog="slug",
        description="Turn text into clean, URL-friendly slugs.",
        epilog="With no TEXT, every line of standard input is slugified.",
    )
    parser.add_argument("text", nargs="*", help="text to slugify; several are joined with spaces")
    parser.add_argument(
        "-s",
        "--sep",
        default="-",
        type=_separator,
        metavar="CHAR",
        help="separator between words, an ASCII punctuation character (default: -)",
    )
    parser.add_argument(
        "-m",
        "--max",
        type=_max_len,
        metavar="N",
        dest="max_len",
        help="maximum slug length, cut at a word boundary when possible",
    )
    parser.add_argument(
        "-k", "--keep-case", action="store_true", help="keep the original letter case"
    )
    parser.add_argument(
        "-V", "--version", action="version", version=f"%(prog)s {version(_DISTRIBUTION)}"
    )
    return parser


def main(argv: Sequence[str] | None = None) -> int:
    """Run the command line tool and return its exit code.

    Invalid usage makes argparse exit with code 2 (via SystemExit).
    """
    args = _parser().parse_args(argv)

    def make(text: str) -> str:
        return slugify(text, separator=args.sep, max_len=args.max_len, keep_case=args.keep_case)

    try:
        if args.text:
            print(make(" ".join(args.text)))
        else:
            for line in sys.stdin:
                print(make(line.rstrip("\r\n")))
        sys.stdout.flush()
    except BrokenPipeError:
        # `slug < big.txt | head` closed our stdout early: not an error. Point
        # stdout at devnull so Python doesn't complain again while exiting.
        os.dup2(os.open(os.devnull, os.O_WRONLY), sys.stdout.fileno())
    except OSError as err:
        print(f"slug: {err}", file=sys.stderr)
        return 1
    return 0

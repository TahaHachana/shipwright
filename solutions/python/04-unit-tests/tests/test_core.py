"""Unit tests, including private helpers that users never call directly."""

import pytest

from slug import InvalidSeparatorError, slugify
from slug._core import _truncate


def test_default_separator_is_dash() -> None:
    assert slugify("a b") == "a-b"


@pytest.mark.parametrize("separator", ["-", "_", ".", "~", "+"])
def test_accepts_ascii_punctuation(separator: str) -> None:
    assert slugify("a b", separator=separator) == f"a{separator}b"


@pytest.mark.parametrize("separator", ["x", "", "--", " ", "é"])
def test_rejects_other_separators(separator: str) -> None:
    with pytest.raises(InvalidSeparatorError) as excinfo:
        slugify("a b", separator=separator)
    assert excinfo.value.separator == separator


def test_invalid_separator_is_a_value_error() -> None:
    with pytest.raises(ValueError, match="invalid separator 'x'"):
        slugify("a b", separator="x")


def test_rejects_negative_max_len() -> None:
    with pytest.raises(ValueError, match="must not be negative"):
        slugify("a b", max_len=-1)


def test_non_ascii_letters_act_as_separators() -> None:
    # Until we add transliteration, anything outside ASCII splits words.
    assert slugify("café au lait") == "caf-au-lait"


@pytest.mark.parametrize(
    ("slug", "max_len", "expected"),
    [
        ("hello-world", 11, "hello-world"),
        ("hello-world", 5, "hello"),
        ("hello-world", 6, "hello"),
        ("hello-world", 8, "hello"),
        ("hello", 3, "hel"),
        ("hello", 0, ""),
        ("", 3, ""),
    ],
)
def test_truncate(slug: str, max_len: int, expected: str) -> None:
    assert _truncate(slug, max_len, "-") == expected

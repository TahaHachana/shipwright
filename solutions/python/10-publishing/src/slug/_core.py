"""The implementation of :func:`slug.slugify`.

The leading underscore marks this module as private: import from ``slug``.
"""

import re
import string

from anyascii import anyascii

_WORD = re.compile(r"[A-Za-z0-9]+")
_PUNCTUATION = frozenset(string.punctuation)


class InvalidSeparatorError(ValueError):
    """Raised when the separator is not a single ASCII punctuation character.

    It is a :class:`ValueError`, so ``except ValueError`` catches it too.

    Attributes:
        separator: The rejected separator.
    """

    def __init__(self, separator: str) -> None:
        super().__init__(
            f"invalid separator {separator!r}: expected one ASCII punctuation character"
        )
        self.separator = separator


def slugify(
    text: str,
    *,
    separator: str = "-",
    max_len: int | None = None,
    keep_case: bool = False,
) -> str:
    """Turn *text* into a URL-friendly slug.

    The text is first transliterated to ASCII (``"Crème"`` becomes
    ``"Creme"``). Then every run of characters that are not ASCII letters or
    digits becomes a single *separator*, and separators at both ends are
    removed.

    >>> slugify("Hello, World!")
    'hello-world'
    >>> slugify("Crème Brûlée")
    'creme-brulee'
    >>> slugify("one two three", separator="_", max_len=9)
    'one_two'

    Args:
        text: The text to slugify.
        separator: Placed between words. Must be one ASCII punctuation
            character, such as ``-``, ``_`` or ``.``.
        max_len: Maximum length of the slug. It is cut at the last word
            boundary that fits; a single longer word is cut mid-word.
        keep_case: Keep the original letter case instead of lowercasing.

    Returns:
        The slug. It only contains ASCII letters, digits and *separator*.

    Raises:
        InvalidSeparatorError: If *separator* is not one ASCII punctuation
            character.
        ValueError: If *max_len* is negative.
    """
    if len(separator) != 1 or separator not in _PUNCTUATION:
        raise InvalidSeparatorError(separator)
    if max_len is not None and max_len < 0:
        msg = f"max_len must not be negative, got {max_len}"
        raise ValueError(msg)

    slug = separator.join(_WORD.findall(anyascii(text)))
    if not keep_case:
        slug = slug.lower()
    if max_len is not None:
        slug = _truncate(slug, max_len, separator)
    return slug


def _truncate(slug: str, max_len: int, separator: str) -> str:
    """Cut *slug* to at most *max_len* characters, preferring a word boundary."""
    if len(slug) <= max_len:
        return slug
    head = slug[:max_len]
    if slug[max_len] == separator:
        return head
    end = head.rfind(separator)
    return head[:end] if end >= 0 else head

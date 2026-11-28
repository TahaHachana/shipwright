"""Turn arbitrary text into clean, URL-friendly slugs.

>>> from slug import slugify
>>> slugify("  Hello, World! ")
'hello-world'
"""

from slug._core import InvalidSeparatorError, slugify

__all__ = ["InvalidSeparatorError", "slugify"]

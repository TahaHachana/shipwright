"""Run the shared test vectors from the Shipwright spec against the public API."""

import json
from pathlib import Path
from typing import Any

import pytest

from slug import InvalidSeparatorError, slugify

VECTORS = json.loads((Path(__file__).parent / "data" / "vectors.json").read_text("utf-8"))


@pytest.mark.parametrize("case", VECTORS["cases"], ids=lambda case: case["name"])
def test_spec_vector(case: dict[str, Any]) -> None:
    if case.get("unicode"):
        pytest.skip("transliteration arrives in stage 5")
    assert slugify(case["input"], **case.get("options", {})) == case["expected"]


@pytest.mark.parametrize("separator", VECTORS["invalid_separators"])
def test_spec_invalid_separator(separator: str) -> None:
    with pytest.raises(InvalidSeparatorError):
        slugify("a b", separator=separator)

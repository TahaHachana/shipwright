"""Shipwright probe: run the official spec vectors against the reader's package.

Runs inside the reader's own environment (``uv run python probe.py``).
"""

import inspect
import json
import os
import sys

import slug

vectors = json.loads(open(os.environ["SHIPWRIGHT_VECTORS"], encoding="utf-8").read())
unicode = os.environ.get("SHIPWRIGHT_UNICODE") == "1"
failures = 0
total = 0


def check(ok: bool, message: str) -> None:
    global failures, total
    total += 1
    if not ok:
        failures += 1
        print(message)


params = inspect.signature(slug.slugify).parameters
for name in ("separator", "max_len", "keep_case"):
    check(
        name in params and params[name].kind is inspect.Parameter.KEYWORD_ONLY,
        f"slugify() should take {name!r} as a keyword-only argument",
    )
check(
    issubclass(slug.InvalidSeparatorError, ValueError),
    "InvalidSeparatorError should be a subclass of ValueError",
)

for case in vectors["cases"]:
    if case.get("unicode") and not unicode:
        continue
    try:
        got = slug.slugify(case["input"], **case.get("options", {}))
    except Exception as err:  # noqa: BLE001
        check(False, f"{case['name']}: raised {err!r}")
        continue
    check(
        got == case["expected"],
        f"{case['name']}: input {case['input']!r} gave {got!r}, expected {case['expected']!r}",
    )

for separator in vectors["invalid_separators"]:
    try:
        slug.slugify("a b", separator=separator)
    except slug.InvalidSeparatorError:
        check(True, "")
    else:
        check(False, f"separator {separator!r} was accepted but must be rejected")

if failures:
    print(f"{failures} of {total} spec checks failed")
    sys.exit(1)
print(f"{total} spec checks passed")

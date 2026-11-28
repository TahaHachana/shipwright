# Stage 3 — The library

check_python_project

section "API & docs"
check_run "slug exports slugify and InvalidSeparatorError" "re-export them in src/slug/__init__.py and list them in __all__" \
    uv run --quiet python -c "from slug import slugify, InvalidSeparatorError; import slug; assert set(slug.__all__) >= {'slugify', 'InvalidSeparatorError'}"
check_run "the package and slugify have docstrings" "add a module docstring and a docstring on slugify" \
    uv run --quiet python -c "import slug; assert slug.__doc__ and slug.slugify.__doc__"
check_run "slugify has type hints" "annotate every parameter and the return type" \
    uv run --quiet python -c "import inspect, slug; s = inspect.signature(slug.slugify); assert s.return_annotation is not inspect.Signature.empty and all(p.annotation is not inspect.Parameter.empty for p in s.parameters.values())"
check_file src/slug/py.typed "an empty marker file telling type checkers the package is typed"

section "Behaviour (spec vectors, ASCII only)"
probe_spec "slugify matches the spec for ASCII input" 0
warn_uncommitted

# slug

[![CI](https://github.com/your-user/slug/actions/workflows/ci.yml/badge.svg)](https://github.com/your-user/slug/actions/workflows/ci.yml)

Turn any text into a clean, URL-friendly slug — as a Python library or a command-line tool.

```text
"Crème Brûlée: a recipe!"  ->  creme-brulee-a-recipe
```

## Install the CLI

```sh
uv tool install git+https://github.com/your-user/slug
# or: pipx install git+https://github.com/your-user/slug
```

## Use the CLI

```console
$ slug "Hello, World!"
hello-world
$ slug --sep _ --max 9 "one two three"
one_two
$ printf 'First post\nSecond post\n' | slug
first-post
second-post
```

Run `slug --help` for all options. `python -m slug` works too.

## Use the library

```sh
uv add git+https://github.com/your-user/slug
# or: pip install git+https://github.com/your-user/slug
```

```python
from slug import InvalidSeparatorError, slugify

print(slugify("Crème Brûlée"))  # creme-brulee
print(slugify("one two three", separator="_", max_len=9))  # one_two

try:
    slugify("text", separator="x")
except InvalidSeparatorError as err:
    print(err.separator)  # x
```

The package is fully typed. For the API reference: `python -m pydoc slug.slugify`.

## Supported Python versions

Every Python release that is still [supported upstream](https://devguide.python.org/versions/):
currently 3.11 to 3.15. Dropping a version is announced in the [changelog](CHANGELOG.md).

## Contributing

Contributions are welcome! Please read [CONTRIBUTING.md](CONTRIBUTING.md) first.
Everyone taking part is expected to follow the [Code of Conduct](CODE_OF_CONDUCT.md).
To report a security problem, see [SECURITY.md](SECURITY.md).

## License

[MIT](LICENSE)

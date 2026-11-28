# Stage 6 — The CLI & integration tests

<div class="stage-goal">

**Goal:** a `slug` command (also runnable as `python -m slug`) that follows the
[spec's CLI](../spec/slug.md#command-line-interface), built with the standard
library and tested both in-process and as a real process.

**Why it matters:** a CLI is an API too. Scripts depend on its output, options
and exit codes. In Python, entry points are how an installed package becomes
a command on the user's `PATH`.

</div>

## Task 6.1 — The program

Write `src/slug/cli.py` with a `main(argv=None) -> int` function using
[`argparse`](https://docs.python.org/3/library/argparse.html):

- text arguments → one slug from all of them joined with spaces,
- no arguments → one slug per line of standard input,
- `--sep/-s`, `--max/-m`, `--keep-case/-k`, `--version/-V`, `--help/-h`,
- invalid usage → exit code **2**, I/O error → **1**, a closed pipe
  (`slug < big.txt | head -1`) → **0**.

- [ ] `uv run python -c "from slug.cli import main; main(['Hello, World!'])"` prints `hello-world`

<details class="hint">
<summary>Hint 1 — validating options through the library</summary>

Give `--sep` a `type=` function that calls `slugify("", separator=value)` and
turns `InvalidSeparatorError` into `argparse.ArgumentTypeError`. argparse then
prints a usage error and exits with code 2 by itself. The rule stays in one
place, the library.

</details>

<details class="hint">
<summary>Hint 2 — the version</summary>

Don't hard-code it. `importlib.metadata.version("slug")` reads the installed
distribution's version, which comes from `pyproject.toml`. Use it with
`action="version"`.

</details>

<details class="hint">
<summary>Hint 3 — broken pipes</summary>

Python raises `BrokenPipeError` when the reader goes away. Catch it, and follow
the [Python docs' advice](https://docs.python.org/3/library/signal.html#note-on-sigpipe):
point stdout at `os.devnull` so the interpreter doesn't complain again at exit.

</details>

<details class="solution">
<summary>Solution</summary>

`src/slug/cli.py`:

```python
{{#include ../../solutions/python/06-cli/src/slug/cli.py}}
```

</details>

## Task 6.2 — Entry points

Make the command available two ways:

1. **`slug`**: declare a console script in `[project.scripts]`. Installers
   generate a small launcher in the environment's `bin/` (`Scripts\` on Windows).
2. **`python -m slug`**: add `src/slug/__main__.py`.

- [ ] after `uv sync`, `uv run slug "Hello"` prints `hello`
- [ ] `uv run python -m slug --version` prints the version

<details class="solution">
<summary>Solution</summary>

`pyproject.toml`:

```toml
[project.scripts]
# Installing the package creates a `slug` command that calls slug.cli.main().
slug = "slug.cli:main"
```

`src/slug/__main__.py`:

```python
{{#include ../../solutions/python/06-cli/src/slug/__main__.py}}
```

The launcher passes `main()`'s return value to `sys.exit`, so returning an `int`
sets the exit code.

</details>

## Task 6.3 — Try it like a user

```sh
uv run slug --sep _ "Crème Brûlée"
printf 'a b\nc d\n' | uv run slug
uv run slug --sep x foo; echo "exit code: $?"
uv tool install --editable .      # a global `slug` from your checkout
```

- [ ] options work before *and* after the text (argparse allows both)

## Task 6.4 — Test it

In `tests/test_cli.py`:

1. call `main([...])` **in-process**, with pytest's `capsys` fixture capturing
   output, `monkeypatch` replacing `sys.stdin`, and `SystemExit` caught for the
   cases where argparse exits,
2. run the real program **once in a new process** (`sys.executable -m slug`) to
   check what in-process tests can't: the real exit code and streams.

- [ ] `uv run pytest` passes

<details class="solution">
<summary>Solution</summary>

`tests/test_cli.py`:

```python
{{#include ../../solutions/python/06-cli/tests/test_cli.py}}
```

```sh
uv run pytest
git add -A && git commit -m "Add slug command-line tool"
```

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify python 6
```

</div>

## Going further

- [`click`](https://click.palletsprojects.com) and [`typer`](https://typer.tiangolo.com)
  are popular alternatives to argparse. Adding either would make every *library*
  user install it too: consider an optional extra (`pip install slug[cli]`)
  in that case.
- Shell completion for argparse: [`argcomplete`](https://pypi.org/project/argcomplete/).

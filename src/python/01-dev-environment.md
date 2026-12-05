# Stage 1 — Development environment

<div class="stage-goal">

**Goal:** a project directory with a pinned Python version that uv installs for
everyone, so `python` means the same thing for you, for CI and for contributors.

**Why it matters:** "which Python?" is the classic first hurdle for a Python
contributor: system Python, Homebrew, pyenv, conda… A pinned version that a
single tool installs on demand removes the whole question.

</div>

Read [Isolated environments](../common/environments.md) first if toolchain
pinning is new to you.

## Task 1.1 — Install the tools

Install [uv](https://docs.astral.sh/uv/getting-started/installation/), which
manages both Python versions and your project's dependencies, and the
[GitHub CLI](https://cli.github.com) (`gh`), which you'll use from stage 2 on.
You don't need to install Python yourself: uv will.

- [ ] `uv --version` prints a version
- [ ] `gh --version` prints a version

<details class="hint">
<summary>Hint 1</summary>

`curl -LsSf https://astral.sh/uv/install.sh | sh` installs uv into
`~/.local/bin`. Most package managers have it too. `uv self update` upgrades a
standalone install later.

</details>

## Task 1.2 — Pin Python

Create a directory `slug` (your repository from now on). Pin the newest stable
Python release in a `.python-version` file and let uv install it.

- [ ] `.python-version` contains a version like `3.15`
- [ ] `uv run --no-project python --version` prints that version

<details class="hint">
<summary>Hint 1</summary>

`uv python pin 3.15` writes the file, and `uv python install` installs what it
says. uv's Pythons are standalone builds kept in its own directory, so they never
touch the system Python. `uv python list` shows what's available and installed.

</details>

<details class="hint">
<summary>Hint 2 — which version?</summary>

[devguide.python.org/versions](https://devguide.python.org/versions/) lists every
release and its end of life. Develop on the newest one, and support all the
maintained ones (you'll declare that in stage 2).

</details>

<details class="solution">
<summary>Solution</summary>

```console
$ mkdir slug && cd slug
$ uv python pin 3.15
Pinned `.python-version` to `3.15`
$ uv python install
$ uv run --no-project python --version
Python 3.15.2
```

Pin the *minor* version (`3.15`), not a patch (`3.15.2`): uv then uses the newest
3.15 patch release it has, and everyone still runs 3.15.

</details>

## Check your work

<div class="checkpoint">

Install the checker (see [How to use this book](../how-to-use.md#installing-the-checker)),
then from the project root:

```sh
shipwright-verify python 1
```

</div>

## Going further

- `uv python find` shows which interpreter uv would use, and why.
- Read [Python versions in uv](https://docs.astral.sh/uv/concepts/python-versions/).
- uv itself can be pinned: `required-version` in `[tool.uv]` (stage 2 adds
  `pyproject.toml`) makes older uv releases refuse to run on the project.

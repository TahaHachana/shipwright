# Stage 1 — Isolated dev environment

<div class="stage-goal">

**Goal:** a project directory with a dev container and a pinned Python version
that uv installs for everyone, so `python` means the same thing for you, for CI
and for contributors.

**Why it matters:** "which Python?" is the classic first hurdle for a Python
contributor: system Python, Homebrew, pyenv, conda… A pinned version that a
single tool installs on demand removes the whole question.

</div>

Read [Isolated environments & dev containers](../common/devcontainers.md) first if
dev containers are new to you.

## Task 1.1 — Install the tools

Install a container engine (Podman or Docker) and the dev container CLI.

- [ ] `podman --version` (or `docker --version`) prints a version
- [ ] `devcontainer --version` prints a version

> **Going native instead?** [Install uv](https://docs.astral.sh/uv/getting-started/installation/)
> (`curl -LsSf https://astral.sh/uv/install.sh | sh`), skip to task 1.3, and
> ignore container-related warnings from the checker.

## Task 1.2 — Describe the environment

Create a directory `slug` (your repository from now on) and add
`.devcontainer/devcontainer.json` that:

- uses a plain Debian base image, **not** a Python image (uv will provide Python),
- adds the GitHub CLI as a *feature*,
- installs a **pinned** uv release, then the project's Python, after creation.

- [ ] `devcontainer up --workspace-folder .` succeeds (add `--docker-path podman` for Podman)
- [ ] `devcontainer exec --workspace-folder . ~/.local/bin/uv --version` works

<details class="hint">
<summary>Hint 1 — why not a Python image?</summary>

`mcr.microsoft.com/devcontainers/python` works too, but then there are *two*
Pythons to keep in sync: the image's and the one your project pins. With uv
managing the interpreter, the image only needs a shell and `curl`.

</details>

<details class="hint">
<summary>Hint 2 — pinning uv itself</summary>

The installer script has versioned URLs: `https://astral.sh/uv/0.13.10/install.sh`.
It installs to `~/.local/bin`, which isn't on `PATH` inside `postCreateCommand`
yet, so call it by full path there.

</details>

<details class="solution">
<summary>Solution</summary>

`.devcontainer/devcontainer.json`:

```jsonc
{{#include ../../solutions/python/01-dev-environment/.devcontainer/devcontainer.json}}
```

```sh
mkdir slug && cd slug
mkdir .devcontainer
$EDITOR .devcontainer/devcontainer.json
devcontainer up --docker-path podman --workspace-folder .
devcontainer exec --docker-path podman --workspace-folder . bash
```

`uv python install` fails until task 1.3 creates `.python-version`. Pin first,
or rebuild the container afterwards. Stage 2 appends `uv sync` to this command.

</details>

## Task 1.3 — Pin Python

Pin the newest stable Python release in a `.python-version` file and let uv
install it.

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
then from the project root, inside the container:

```sh
shipwright-verify python 1
```

</div>

## Going further

- `uv python find` shows which interpreter uv would use, and why.
- Read [Python versions in uv](https://docs.astral.sh/uv/concepts/python-versions/).

# Stage 1 — Isolated dev environment

<div class="stage-goal">

**Goal:** a project directory with a dev container and a pinned Rust toolchain,
so `cargo` behaves the same for you, for CI, and for any contributor.

**Why it matters:** the first thing a would-be contributor does is try to build
your project. If that takes an afternoon of guessing versions, many will give up.

</div>

Read [Isolated environments & dev containers](../common/devcontainers.md) first if
dev containers are new to you.

## Task 1.1 — Install the tools

Install a container engine (Podman or Docker) and the dev container CLI. Make
sure both work.

- [ ] `podman --version` (or `docker --version`) prints a version
- [ ] `devcontainer --version` prints a version

<details class="hint">
<summary>Hint 1</summary>

The CLI is an npm package: `npm install -g @devcontainers/cli`. If you don't
have Node.js and don't want it, [DevPod](https://devpod.sh) understands the same
files.

</details>

> **Going native instead?** Install [rustup](https://rustup.rs), skip to task 1.3,
> and ignore container-related warnings from the checker. You can still add the dev
> container for your contributors.

## Task 1.2 — Describe the environment

Create a directory `slug` for the project (this is your repository from now on)
and add `.devcontainer/devcontainer.json` that:

- uses the official Rust dev container image,
- adds the GitHub CLI as a *feature* (you'll use `gh` in later stages),
- prints the Rust version after the container is created.

Then start it and open a shell inside:

- [ ] `devcontainer up --workspace-folder .` succeeds
- [ ] `devcontainer exec --workspace-folder . cargo --version` prints a version

<details class="hint">
<summary>Hint 1 — the image</summary>

Images live at `mcr.microsoft.com/devcontainers/<name>:<tag>`. For Rust:
`mcr.microsoft.com/devcontainers/rust:1-bookworm` (Rust image version 1, Debian
Bookworm).

</details>

<details class="hint">
<summary>Hint 2 — keys you need</summary>

`"image"`, `"features"` (an object whose keys are feature IDs such as
`"ghcr.io/devcontainers/features/github-cli:1"`) and `"postCreateCommand"`.
Comments are allowed: the file format is JSON with comments.

</details>

<details class="hint">
<summary>Hint 3 — using Podman</summary>

Add `--docker-path podman` to every `devcontainer` command. The CLI then sets up
rootless user mapping for you. See the
[Podman notes](../common/devcontainers.md#using-podman).

</details>

<details class="solution">
<summary>Solution</summary>

`.devcontainer/devcontainer.json`:

```jsonc
{{#include ../../solutions/rust/01-dev-environment/.devcontainer/devcontainer.json}}
```

`rustup toolchain install` with no argument installs the project's *active*
toolchain. Right now that's the image's default; after task 1.3 it's the version
pinned in `rust-toolchain.toml`. Doing this explicitly is better than relying on
rustup to install a missing toolchain the first time you run `cargo`, which still
works but is deprecated.

```sh
mkdir slug && cd slug
mkdir .devcontainer
$EDITOR .devcontainer/devcontainer.json
devcontainer up --workspace-folder .          # add --docker-path podman for Podman
devcontainer exec --workspace-folder . bash
```

</details>

## Task 1.3 — Pin the toolchain

The image includes *a* Rust toolchain, but "whatever the image has today" isn't
a version. Add a `rust-toolchain.toml` at the project root that pins:

- a specific stable release (`channel`),
- the `rustfmt`, `clippy` and `rust-analyzer` components.

rustup reads this file automatically in this directory, both inside the container
and on any machine with rustup, including CI.

- [ ] `rustup show active-toolchain` mentions `rust-toolchain.toml`
- [ ] `cargo clippy --version` works

<details class="hint">
<summary>Hint 1</summary>

The file has a single `[toolchain]` table. See the
[rustup book: overrides](https://rust-lang.github.io/rustup/overrides.html#the-toolchain-file).

</details>

<details class="hint">
<summary>Hint 2 — which version?</summary>

Use the current stable release, written without the patch number (`"1.99"`) so
you get the latest patch of it. Check with `rustup check` or on
<https://releases.rs>. A channel of `"stable"` is *not* a pin: it changes every
six weeks.

</details>

<details class="solution">
<summary>Solution</summary>

`rust-toolchain.toml`:

```toml
{{#include ../../solutions/rust/01-dev-environment/rust-toolchain.toml}}
```

`profile = "minimal"` skips the offline docs, which you don't need in a container.
When you update the pin later, do it in its own commit ("Update Rust to 1.100"),
so it's easy to spot if something breaks.

</details>

## Check your work

<div class="checkpoint">

Install the checker (see [How to use this book](../how-to-use.md#installing-the-checker)),
then from the project root, inside the container:

```sh
shipwright-verify rust 1
```

</div>

## Going further

- Try [DevPod](https://devpod.sh) or GitHub Codespaces with the same file: no
  changes needed.
- Replace `"image"` with `"build": { "dockerfile": "Dockerfile" }` and write a
  Containerfile yourself, to see what the image does for you.
- Read about [dev container features](https://containers.dev/implementors/features/)
  and how to publish your own.

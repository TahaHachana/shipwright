# Isolated environments & dev containers

## The problem

"Works on my machine" usually means one of these:

- a different compiler or interpreter version,
- a tool installed globally that the project silently relies on,
- a system library present on your laptop but not on CI or a contributor's machine.

For an open source project this matters twice. **New contributors** should get a
working setup in minutes, not an afternoon. And **you** will juggle many projects
with conflicting requirements.

The cure is an *isolated, declared* environment: the tools a project needs are
written down in files committed to the repository, and installed in a place that
doesn't interfere with anything else.

## Two layers of isolation

| Layer | What it pins | Examples |
|-------|--------------|----------|
| **Toolchain manager** | The language toolchain version, per project | rustup + `rust-toolchain.toml`, `uv` + `.python-version`, `ghcup`, `go.mod`'s `toolchain` line, `global.json` for .NET |
| **Container** | The *whole* OS-level environment: toolchain, system libraries, CLIs | Dev containers, plain Containerfiles, Nix shells |

Every track uses both: the language's own toolchain pin (cheap, and honoured even
by people who don't use containers) inside a dev container (complete and
reproducible).

## Dev containers

The [Development Container specification](https://containers.dev) is an open
standard for describing a development environment in a
`.devcontainer/devcontainer.json` file. It started in VS Code, but it is now
editor-neutral: the reference implementation is a **command-line tool**, and
GitHub Codespaces, DevPod, JetBrains IDEs and others read the same file. You
never need VS Code.

A minimal file:

```jsonc
{
  "name": "my-project",
  "image": "mcr.microsoft.com/devcontainers/rust:1-bookworm",
  "features": {
    "ghcr.io/devcontainers/features/github-cli:1": {}
  },
  "postCreateCommand": "cargo --version"
}
```

- **`image`**: the base image. The official `mcr.microsoft.com/devcontainers/*`
  images come with a non-root user, git, curl and common tools. Use `"build"`
  with a `Dockerfile` instead when you need more control.
- **`features`**: reusable, versioned install scripts ("add the GitHub CLI",
  "add Node 22"…). Browse them at <https://containers.dev/features>.
- **`postCreateCommand`**: runs once after the container is created, which is a
  good place to fetch dependencies.

Your project directory is **bind-mounted** into the container: the files are the
same on both sides. Editing on the host and building in the container both work.

### Installing the tools

You need a container engine and the dev container CLI.

**Podman** (recommended: daemonless and rootless) or **Docker**: install from
your distribution's packages, or [podman.io](https://podman.io/docs/installation)
/ [docs.docker.com](https://docs.docker.com/engine/install/).

**The CLI** is distributed through npm:

```sh
npm install -g @devcontainers/cli
devcontainer --version
```

(No Node.js? [DevPod](https://devpod.sh) is a standalone binary that reads the
same `devcontainer.json`. Run it with `devpod up . --ide none` and then
`ssh <workspace>.devpod`.)

### Everyday commands

```sh
# Build (first time) and start the container for the current project
devcontainer up --workspace-folder .

# Open a shell in it — or run any single command
devcontainer exec --workspace-folder . bash
devcontainer exec --workspace-folder . cargo test

# After changing devcontainer.json: rebuild from scratch
devcontainer up --workspace-folder . --remove-existing-container
```

### Using Podman

Tell the CLI to use Podman with `--docker-path podman` (or create a
`docker` → `podman` alias):

```sh
devcontainer up --docker-path podman --workspace-folder .
devcontainer exec --docker-path podman --workspace-folder . bash
```

With Podman, the CLI adds `--userns=keep-id` (so your user ID is the same inside
and outside the container and file ownership just works) and
`--security-opt label=disable` (for SELinux systems such as Fedora) by itself.
You don't need any Podman-specific settings in `devcontainer.json`, so the same file
works for Docker users.

If you still get "permission denied" on your files inside the container (older CLI
versions, unusual setups), compare `id` inside the container with `ls -ln` on
your files, and see the
[Podman rootless guide](https://github.com/containers/podman/blob/main/docs/tutorials/rootless_tutorial.md).

## Bring your own editor (and dotfiles)

There are two comfortable ways to use a terminal editor such as Helix or Vim.

**1. Edit on the host, build in the container.** Your files are bind-mounted, so
open them with your usual editor and keep a second terminal running
`devcontainer exec --workspace-folder . bash` for builds and tests. Simple, and
your editor config stays untouched. The catch: language servers (rust-analyzer,
gopls, …) run on the host and need a matching host toolchain.

**2. Edit inside the container.** Everything, language server included, runs
in the pinned environment. The official images ship with `vi` (a minimal Vim)
and `nano`. For anything else, use a **dotfiles repository**: the CLI clones it into every
container it creates and runs its install script.

```sh
devcontainer up --workspace-folder . \
  --dotfiles-repository https://github.com/YOUR-USER/dotfiles
```

An `install.sh` in that repository might install Helix and link your config:

```sh
#!/bin/sh
set -e
mkdir -p "$HOME/.config" "$HOME/.local/bin" "$HOME/.local/opt"
ln -sfn "$PWD/helix" "$HOME/.config/helix"

# Helix publishes prebuilt tarballs; pick the latest version from
# https://github.com/helix-editor/helix/releases
if ! command -v hx >/dev/null; then
  v=25.07.1
  curl -fsSL "https://github.com/helix-editor/helix/releases/download/$v/helix-$v-x86_64-linux.tar.xz" \
    | tar -xJ -C "$HOME/.local/opt"
  ln -sf "$HOME/.local/opt/helix-$v-x86_64-linux/hx" "$HOME/.local/bin/hx"
fi

# The Shipwright checker, so it survives container rebuilds
if [ ! -d "$HOME/.local/share/shipwright" ]; then
  git clone --depth 1 https://github.com/TahaHachana/shipwright "$HOME/.local/share/shipwright"
fi
echo 'export PATH="$HOME/.local/bin:$HOME/.local/share/shipwright/verify:$PATH"' >> "$HOME/.bashrc"
```

Your personal tools live in *your* dotfiles, not in the project's
`devcontainer.json`. The project declares only what every contributor needs.

## Without containers

Containers are recommended, not required. Each track's first stage includes a
"native" path using only the language's toolchain manager. You get less isolation
(system libraries and global tools still leak in), but the project-level pin
still ensures everyone uses the same compiler. Contributors can choose; your
project should support both.

## Further reading

- [containers.dev](https://containers.dev): the specification, features and templates
- [devcontainers/cli](https://github.com/devcontainers/cli): the reference CLI
- [Podman documentation](https://docs.podman.io)

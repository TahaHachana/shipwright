# Stage 1 — Development environment

<div class="stage-goal">

**Goal:** a project directory with a pinned GHC, so `cabal` uses the same
compiler for you, for CI, and for any contributor.

**Why it matters:** GHC versions differ in language features, warnings and the
versions of the libraries that ship with them (`base`, `text`…). "Works with my
GHC" is the Haskell version of "works on my machine".

</div>

Read [Isolated environments](../common/environments.md) first if toolchain
pinning is new to you.

## Task 1.1 — Install the tools

Install [GHCup](https://www.haskell.org/ghcup/), Haskell's toolchain manager,
and use it to install cabal. Install the
[GitHub CLI](https://cli.github.com) (`gh`) too: you'll use it from stage 2 on.

- [ ] `ghcup --version` prints a version
- [ ] `cabal --version` prints a version
- [ ] `gh --version` prints a version

<details class="hint">
<summary>Hint 1 — system packages first</summary>

GHC needs a C toolchain and a few libraries to link programs. On Debian or
Ubuntu: `build-essential libffi-dev libgmp-dev libncurses-dev pkg-config
zlib1g-dev`. The GHCup page lists the packages for other systems.

</details>

<details class="hint">
<summary>Hint 2 — a minimal install</summary>

GHCup's installer asks questions, and by default also installs the
"recommended" GHC. You'll pick your GHC in the next task, so you can skip it:
`BOOTSTRAP_HASKELL_MINIMAL=1` installs only `ghcup` itself. Then
`ghcup install cabal --set` installs cabal. Avoid your distribution's `ghc`
and `cabal-install` packages: they give you one fixed version.

</details>

## Task 1.2 — Pin the compiler

GHCup installs GHC both as `ghc` (whichever version is "set") and under a
versioned name such as `ghc-9.10.3`. Create a directory `slug` (your repository
from now on) with a `cabal.project` that tells cabal to always use the versioned
one. cabal reads this file for every command run in the directory, on any
machine with GHCup, including CI. Then install that GHC.

- [ ] `cabal.project` has a `with-compiler` line naming an exact GHC version
- [ ] `ghc-9.10.3 --version` (or your version) works

<details class="hint">
<summary>Hint 1 — which version?</summary>

`ghcup list -t ghc` marks one version as `recommended`: the newest one whose
ecosystem (HLS, popular libraries) is ready. That is a better choice than the
very latest GHC, which libraries often don't support for a few months.

</details>

<details class="solution">
<summary>Solution</summary>

`cabal.project`:

```text
{{#include ../../solutions/haskell/01-dev-environment/cabal.project}}
```

```sh
mkdir slug && cd slug
$EDITOR cabal.project
ghcup install ghc 9.10.3
ghcup install hls   # the language server, for your editor
cabal update
```

There is no package yet, so cabal can't build anything in this directory. That
comes in the next stage. When you change the pin later, do it in its own commit
("Update GHC to 9.10.4"), so it's easy to spot if something breaks.

[HLS](https://haskell-language-server.readthedocs.io) is the language server
Helix, Neovim and most other editors use for Haskell. It picks the GHC that
`cabal.project` names, so install an HLS release that supports it
(`ghcup list -t hls` shows which).

</details>

## Check your work

<div class="checkpoint">

Install the checker (see [How to use this book](../how-to-use.md#installing-the-checker)),
then from the project root:

```sh
shipwright-verify haskell 1
```

</div>

## Going further

- `ghcup tui` is an interactive view of every installed and available tool.
- Read about [Stack](https://docs.haskellstack.org), the other Haskell build
  tool: it pins GHC *and* every package with a Stackage snapshot in `stack.yaml`.

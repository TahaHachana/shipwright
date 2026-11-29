# Stage 2 — Git repository & project layout

<div class="stage-goal">

**Goal:** a git repository containing a cabal package with two components (the
library and the CLI), a license, a README, and a first commit pushed to GitHub.

**Why it matters:** the layout you choose now is what every contributor will
navigate. A license is what makes the code open source at all. See
[Choosing a license](../common/licensing.md).

</div>

## Task 2.1 — Initialize the repository

In your project directory (inside the container, or natively), create a git
repository whose default branch is `main`, and add:

- a `.gitignore` that ignores cabal's build directory,
- an `.editorconfig` so every editor uses the same basic settings.

- [ ] `git status` works and shows branch `main`
- [ ] `.gitignore` ignores `dist-newstyle/`

<details class="hint">
<summary>Hint 1</summary>

`git init -b main`. cabal puts all build output in `dist-newstyle/` next to
`cabal.project`. (The name dates from when cabal had an "old style" and a
"new style" of building. Only the new style is left.)

</details>

<details class="hint">
<summary>Hint 2 — what *not* to put in .gitignore</summary>

Ignore what the *project* produces. Your editor's swap files and your OS's
`.DS_Store` belong in your global ignore file
(`git config --global core.excludesFile`), not in every repository.

</details>

<details class="solution">
<summary>Solution</summary>

```sh
git init -b main
```

`.gitignore`:

```gitignore
{{#include ../../solutions/haskell/02-project-init/.gitignore}}
```

`.editorconfig` (Helix and Neovim read it natively; Vim needs a plugin). Haskell
code is usually indented by 2 spaces, and cabal files by 4:

```ini
{{#include ../../solutions/haskell/02-project-init/.editorconfig}}
```

</details>

## Task 2.2 — Create the package

The project ships two things: a **library** that other Haskell code can depend
on, and an **executable**. In cabal, both are *components* of one *package*,
described by one `.cabal` file:

```text
slug/
├── cabal.project       ← project settings (the pinned GHC, the packages)
├── slug.cabal          ← the package: its metadata and components
├── src/Text/Slug.hs    ← library component (module Text.Slug)
└── app/Main.hs         ← executable component, named slug
```

Name the library's module `Text.Slug`. Haskell modules live in a shared
hierarchy (`Data.Text`, `Network.HTTP.Client`), and a top-level `Slug` would
claim a name that isn't yours.

- [ ] `cabal build all` succeeds
- [ ] `cabal run slug` runs the executable

<details class="hint">
<summary>Hint 1 — cabal init</summary>

`cabal init` asks questions, or takes them as flags:
`cabal init --non-interactive --libandexe --package-name=slug --license=BSD-3-Clause --language=GHC2021`.
It creates `src/MyLib.hs`: rename it to `src/Text/Slug.hs`, and update the module
name, `exposed-modules` and the import in `app/Main.hs`.

</details>

<details class="hint">
<summary>Hint 2 — cabal.project</summary>

Once `cabal.project` exists, cabal only builds the packages it lists. Add
`packages: .` for the one in this directory.

</details>

<details class="solution">
<summary>Solution</summary>

```sh
cabal init --non-interactive --libandexe --package-name=slug \
  --license=BSD-3-Clause --language=GHC2021
mkdir -p src/Text && mv src/MyLib.hs src/Text/Slug.hs
```

`slug.cabal`, as generated, with the module renamed and a synopsis added:

```text
{{#include ../../solutions/haskell/02-project-init/slug.cabal}}
```

A few things to notice:

- `cabal-version` is the version of the *file format*, not of your package.
  `cabal init` writes the version of the cabal you're running, which older
  cabal versions can't read. Lower it to `3.0`: it has everything this project
  needs.
- `common warnings` is a *common stanza*: settings that components `import`.
- `base ^>=4.20.2.0` is a version bound: `>=4.20.2.0 && <4.21`. `base` comes with
  GHC, so this bound means "GHC 9.10". [Stage 7](07-code-quality.md) widens it
  to more GHC versions.
- `GHC2021` is a *language edition*: a set of language extensions that are on by
  default.

`src/Text/Slug.hs`:

```haskell
{{#include ../../solutions/haskell/02-project-init/src/Text/Slug.hs}}
```

`app/Main.hs`:

```haskell
{{#include ../../solutions/haskell/02-project-init/app/Main.hs}}
```

`cabal.project` now also lists the package:

```text
{{#include ../../solutions/haskell/02-project-init/cabal.project}}
```

```sh
cabal build all
cabal run slug
```

The first build downloads Hackage's package list. That needs a `cabal update`,
which the dev container ran for you.

</details>

## Task 2.3 — License it

Haskell libraries are conventionally licensed under **BSD-3-Clause**, which is
what `cabal init` chose above. Make sure `LICENSE` has your name and the year,
and that the `.cabal` file declares the license.

- [ ] `LICENSE` exists with the full text
- [ ] `slug.cabal` declares `license: BSD-3-Clause` and `license-file: LICENSE`

<details class="hint">
<summary>Hint 1</summary>

The `license` field takes an [SPDX expression](https://spdx.org/licenses/).
Hackage shows it on your package page, and tools that check the licenses of a
dependency tree read it from there.

</details>

<details class="solution">
<summary>Solution</summary>

`LICENSE`:

```text
{{#include ../../solutions/haskell/02-project-init/LICENSE}}
```

</details>

## Task 2.4 — Write a first README

Write a short `README.md`: what the project is, an example, the repository
layout, and a **License** section. `cabal init` also created a `CHANGELOG.md`:
keep it, you'll rewrite it in [stage 8](08-docs.md).

- [ ] `README.md` exists and has a License section

<details class="solution">
<summary>Solution</summary>

````markdown
{{#include ../../solutions/haskell/02-project-init/README.md}}
````

</details>

## Task 2.5 — Commit and publish on GitHub

Make your first commit and push it to a new **public** GitHub repository named
`slug`.

- [ ] `git log` shows a commit containing all the files above
- [ ] `dist-newstyle/` is **not** committed
- [ ] `git remote get-url origin` points to your GitHub repository

<details class="hint">
<summary>Hint 1</summary>

Look at `git status` before `git add -A`: if `dist-newstyle/` shows up, fix
`.gitignore` first. `gh repo create` can create the repository, add the remote
and push in one go. Run `gh auth login` once first.

</details>

<details class="solution">
<summary>Solution</summary>

```sh
git status                # check: no dist-newstyle/
git add -A
git commit -m "Create cabal package with library and executable"
gh auth login
gh repo create slug --public --source . --push
```

Without `gh`: create an empty repository on github.com (no README, no license:
you have those), then:

```sh
git remote add origin git@github.com:YOUR-USER/slug.git
git push -u origin main
```

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify haskell 2
```

</div>

## Going further

- Protect `main` with a ruleset now (see
  [Git and GitHub for maintainers](../common/git-and-github.md#protect-main)).
  You'll add required status checks in stage 9.
- Read the [cabal user guide](https://cabal.readthedocs.io/en/stable/cabal-package-description-file.html)
  on package descriptions. Projects with several packages list them all in
  `cabal.project`.
- Format the `.cabal` file with [cabal-gild](https://github.com/tfausak/cabal-gild),
  so that adding a dependency never starts an argument about alignment.

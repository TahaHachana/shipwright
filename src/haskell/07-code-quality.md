# Stage 7 — Code quality

<div class="stage-goal">

**Goal:** formatting and linting enforced by tools whose versions are pinned,
stricter GHC warnings, a declared list of supported GHC versions, and a git hook
that catches problems before they're committed.

**Why it matters:** in a project with many contributors, tools should settle
style questions, not reviewers. And Haskell users build your package with
*their* GHC, so you need to know which versions you support, and prove it.

</div>

## Task 7.1 — Formatting with ormolu

Install [ormolu](https://github.com/tweag/ormolu) at a pinned version and format
every Haskell file. Look at the diff before you commit it.

- [ ] `ormolu --mode check $(git ls-files '*.hs')` passes

<details class="hint">
<summary>Hint 1 — installing a pinned version</summary>

`cabal install ormolu-0.9.0.0` builds it with your GHC and puts it in
`~/.local/bin`. Write the version down (in `CONTRIBUTING.md` and the dev
container script) so everyone formats the same way: two versions of a
formatter can disagree.

</details>

<details class="hint">
<summary>Hint 2 — ormolu or fourmolu?</summary>

ormolu has almost no options, on purpose: there's nothing to argue about.
[fourmolu](https://github.com/fourmolu/fourmolu) is a fork with a
configuration file (indentation, comma style…). Both are common. Pick one and
never discuss it again.

</details>

<details class="solution">
<summary>Solution</summary>

```sh
cabal install ormolu-0.9.0.0
ormolu --mode inplace $(git ls-files '*.hs')
git diff
```

The most visible change: `import qualified Data.Text as T` becomes
`import Data.Text qualified as T`. ormolu reads `slug.cabal`, sees `GHC2021`, which
enables the `ImportQualifiedPost` extension, and uses its syntax.

</details>

## Task 7.2 — Lints with HLint

Install [HLint](https://github.com/ndmitchell/hlint) at a pinned version, run it,
and fix or deliberately ignore what it reports. Add a `.hlint.yaml` with a few
project rules:

- always import `Data.Text` and `Data.Text.IO` as `T`,
- ban partial functions such as `head` and `fromJust`, which crash on some
  inputs.

- [ ] `hlint .` prints `No hints`

<details class="hint">
<summary>Hint 1</summary>

`cabal install hlint-3.10`, in its own command: ormolu and hlint need different
versions of the same GHC parser library, so cabal can't install both at
once. `hlint --default` prints a complete configuration file with every option
commented. Start from that, or write the few lines you need.

</details>

<details class="solution">
<summary>Solution</summary>

`.hlint.yaml`:

```yaml
{{#include ../../solutions/haskell/07-code-quality/.hlint.yaml}}
```

</details>

## Task 7.3 — Warnings, and the GHC versions you support

1. Turn on more warnings in the `common warnings` stanza: at least `-Wcompat`
   (warns about changes coming in future GHCs), `-Wincomplete-uni-patterns`,
   `-Wmissing-export-lists`, `-Wredundant-constraints` and `-Wunused-packages`.
   Fix what they find.
2. Declare the GHC versions you support with `tested-with`, and widen the
   bounds of `base` (and `text`, which also comes with GHC) so they all fit.

- [ ] `cabal build all --enable-tests --ghc-options=-Werror` passes
- [ ] there's **no** `-Werror` in the `.cabal` file

<details class="hint">
<summary>Hint 1 — why not -Werror in the .cabal file?</summary>

Every GHC release adds warnings. With `-Werror` in your package, the next GHC
would make your *users'* builds fail over a warning you never saw. Hackage warns
about it, and many distributions patch it out. Use `--ghc-options=-Werror` on
the command line, in CI and in your hook.

</details>

<details class="hint">
<summary>Hint 2 — which GHC versions?</summary>

A common policy is "the last three or four major versions". Each GHC ships one
version of `base`: 9.6 has `base-4.18`, 9.8 has 4.19, 9.10 has 4.20, 9.12 has
4.21. So supporting 9.6 to 9.12 means `base >=4.18 && <4.22`. `text` ships with
GHC too (9.6 has `text-2.0`). cabal could build a newer one, but accepting the
version each GHC ships lets it reuse that copy, and keeps your package usable
where only the installed versions are allowed, as in Linux distributions:
`text >=2.0 && <2.2`. The
[GHC base version table](https://gitlab.haskell.org/ghc/ghc/-/wikis/commentary/libraries/version-history)
lists them all. CI tests every version you claim in stage 9.

</details>

<details class="hint">
<summary>Hint 3 — an unused package that isn't</summary>

`-Wunused-packages` flags `slug` in the doctests suite: the program never
imports it, because doctest-parallel loads the library at run time. Keep the
dependency, which makes cabal build the library first, and turn the warning off
for that one suite with `-Wno-unused-packages`.

</details>

<details class="solution">
<summary>Solution</summary>

`slug.cabal`:

```text
{{#include ../../solutions/haskell/07-code-quality/slug.cabal}}
```

</details>

## Task 7.4 — A pre-commit hook everyone can use

Git hooks live in `.git/hooks/`, which isn't committed. Store yours in a
committed `.githooks/` directory instead, and point git at it. The hook should
check the formatting and run HLint.

- [ ] `.githooks/pre-commit` is executable and committed
- [ ] `git config core.hooksPath` prints `.githooks`
- [ ] a badly formatted file makes `git commit` fail

<details class="hint">
<summary>Hint 1</summary>

A hook is any executable file named after the hook. If it exits non-zero, the
commit is aborted. `git commit --no-verify` skips hooks in an emergency. Keep it
fast: formatting and lints take seconds, while a full build doesn't belong in a
hook. CI builds every commit.

</details>

<details class="solution">
<summary>Solution</summary>

`.githooks/pre-commit`:

```sh
{{#include ../../solutions/haskell/07-code-quality/.githooks/pre-commit}}
```

```sh
chmod +x .githooks/pre-commit
git config core.hooksPath .githooks
git add -A && git commit -m "Enforce formatting, lints and warnings"
```

Also add the two tools to the dev container, at the same versions. The end of
`.devcontainer/install-haskell.sh`:

```sh
{{#include ../../solutions/haskell/07-code-quality/.devcontainer/install-haskell.sh:27:}}
```

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify haskell 7
```

</div>

## Going further

- Install every GHC in `tested-with` with GHCup and build with each:
  `cabal build all -w ghc-9.6.7`. Which bound would you have gotten wrong?
- [Stan](https://github.com/kowainik/stan) finds more problems than HLint, such as
  partial functions inside your dependencies' APIs.
- Format the `.cabal` file too, with [cabal-gild](https://github.com/tfausak/cabal-gild).

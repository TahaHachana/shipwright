# Stage 5 — Using libraries

<div class="stage-goal">

**Goal:** transliterate Unicode with a package from Hackage, give every
dependency sensible version bounds, pin what the solver sees, and pass the
**full** spec.

**Why it matters:** every dependency is code you ship to your users and must
keep up to date. Haskell has no lockfile that your users inherit: cabal's solver
picks versions *on their machine*, within the bounds you declare. Your bounds
are the contract, so they need care.

</div>

## Task 5.1 — Choose a package

You need something that turns `Crème Brûlée` into `Creme Brulee`. Search
[Hackage](https://hackage.haskell.org/packages/search?terms=transliterate) and
compare the candidates on:

- **license**: compatible with BSD-3-Clause?
- **maintenance**: recent uploads? does it build with current GHCs?
- **weight**: what does it depend on? does it need a system library?
- **API fit**: does it do what the spec needs?

- [ ] you can explain your choice in one sentence (put it in the commit message!)

<details class="hint">
<summary>Hint 1</summary>

A package's Hackage page lists its dependencies, its license, its upload
history and, at the bottom, "Reverse dependencies". The
[Hackage matrix](https://matrix.hackage.haskell.org) shows which GHC versions
it builds with.

</details>

<details class="hint">
<summary>Hint 2</summary>

[`unidecode`](https://hackage.haskell.org/package/unidecode) depends on `base`
only, is BSD-3-Clause, and has a one-function API: `unidecode :: Char -> String`.
It hasn't changed in years, which for a table of transliterations is a feature.
[`text-icu`](https://hackage.haskell.org/package/text-icu) can transliterate too
(with ICU's `Any-Latin; Latin-ASCII`), but it needs the ICU C library installed
on every machine that builds it. The reference solution uses `unidecode`.

</details>

## Task 5.2 — Add it, and use it

Add the package to the **library's** `build-depends`. Then transliterate the
input before the existing pipeline (spec step 1), update the unit test that
recorded the old behaviour, and remove the `unicode` filter from
`VectorsSpec.hs`.

- [ ] `cabal test all` passes **all** vectors, Unicode ones included
- [ ] `slugify "a日b"` is `"a-b"`

<details class="hint">
<summary>Hint 1 — characters it doesn't know</summary>

Try `unidecode '日'` in `cabal repl`: it returns `""`. If you drop the character,
`a日b` becomes `ab`, but the spec says that a character without a
transliteration acts like punctuation. Turn an empty result into a space.

</details>

<details class="solution">
<summary>Solution</summary>

The changed part of `src/Text/Slug.hs`, plus `import Text.Unidecode (unidecode)`:

```haskell
{{#include ../../solutions/haskell/05-dependencies/src/Text/Slug.hs:134:153}}
```

In `test/Text/SlugSpec.hs`, the old test becomes:

```haskell
{{#include ../../solutions/haskell/05-dependencies/test/Text/SlugSpec.hs:18:22}}
```

```sh
git add -A
git commit -m "Transliterate non-ASCII text with unidecode" \
  -m "unidecode only depends on base and does it in one call."
```

</details>

## Task 5.3 — Version bounds

A Haskell package declares a range of versions for each dependency, and the
users' solver picks one. Without an upper bound, a future release that breaks
your code would be picked too, and your package would stop building for
everyone. Read the [PVP](https://pvp.haskell.org): in `A.B.C.D`, a change of
`A.B` may break you, a change of `C` only adds things.

- [ ] every dependency of the library has a lower and an upper bound
- [ ] you can say what `unidecode ^>=0.1.0.4` allows

<details class="hint">
<summary>Hint 1 — the caret operator</summary>

`^>=0.1.0.4` means `>=0.1.0.4 && <0.2`: at least the version you tested, and
anything the PVP says is compatible with it. It's the usual way to write bounds,
and what `cabal init` used for `base`. When a dependency releases a new major
version, you test it and widen the bound (`>=0.1.0.4 && <0.3`). Stage 12 shows
how to do that without a release.

</details>

<details class="solution">
<summary>Solution</summary>

```text
{{#include ../../solutions/haskell/05-dependencies/slug.cabal:21:24}}
```

</details>

## Task 5.4 — Pin what the solver sees

Bounds describe what *may* work. For your own builds and CI you also want the
same versions every time, until you decide to update. cabal has two ways to
pin, and they pin different things:

- `index-state` in `cabal.project`: the solver sees Hackage as it was at that
  moment. A release made after that date can't change your build.
- `cabal freeze`: writes `cabal.project.freeze`, with the exact version of every
  package in the build plan, including `base` and the other libraries that
  come with GHC.

Add an `index-state`. Then run `cabal freeze`, read the file, and delete it.

- [ ] `cabal.project` has an `index-state`
- [ ] you can explain why this project doesn't commit a freeze file

<details class="hint">
<summary>Hint 1 — which date?</summary>

`cabal update` prints the index state it downloaded. Any time after the latest
release of each of your dependencies works. Moving it forward is how you update
everything at once, in a commit of its own.

</details>

<details class="hint">
<summary>Hint 2 — why no freeze file?</summary>

Look at the `base` line in `cabal.project.freeze`: it pins GHC's own version of
`base`, so the project would only build with exactly this GHC. From stage 7
this project supports four GHC versions, and CI builds each of them. A
freeze file suits an *application* built with a single compiler, such as a
web service. A library tested across compilers is better served by `index-state`.

</details>

<details class="solution">
<summary>Solution</summary>

`cabal.project`:

```text
{{#include ../../solutions/haskell/05-dependencies/cabal.project}}
```

```sh
cabal freeze && grep -E 'base|unidecode' cabal.project.freeze
rm cabal.project.freeze
```

Your *users* are not affected by either: cabal ignores `cabal.project` of the
packages it downloads. Only your bounds travel with your package.

</details>

## Task 5.5 — Dependencies from source

Hackage isn't the only source. Try these **temporarily** (on a throwaway
branch), building after each change:

1. **From git**: a `source-repository-package` stanza in `cabal.project`,
   pinned to a tag or commit of [unidecode's repository](https://github.com/mwotton/unidecode).
2. **From a local path**: clone it next to your project, add its directory to
   `packages:` in `cabal.project`, and add a `trace` to its code to prove that
   your build uses your copy.

- [ ] you know when to use each one, and why neither is allowed in a Hackage release

<details class="hint">
<summary>Hint 1 — syntax</summary>

```text
source-repository-package
    type: git
    location: https://github.com/mwotton/unidecode
    tag: <commit or tag>

packages: . ../unidecode
```

`git ls-remote --tags <url>` lists the tags.

</details>

<details class="solution">
<summary>Solution: when to use what</summary>

| Source | Use it when | In a Hackage release? |
|--------|-------------|----------------------|
| Hackage, with bounds | the normal case | ✅ |
| `source-repository-package` | you need an unreleased fix | ❌ it lives in `cabal.project`, which isn't part of your package |
| `packages: ../dir` | developing two packages together; local experiments | ❌ same reason |
| [Stackage](https://www.stackage.org) snapshot | you want a set of versions known to build together | only as a curated set your users may choose |

Both source kinds override Hackage for *your* builds only, which is exactly why
they can't be published. When you're done:
`git switch main && git branch -D <throwaway-branch>`.

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify haskell 5
```

</div>

## Going further

- `cabal outdated` lists dependencies whose newest release is outside your
  bounds. Stage 12 runs it every week.
- [`cabal-plan`](https://hackage.haskell.org/package/cabal-plan) shows the
  build plan as a tree, and `cabal-plan license-report` lists the license of every
  package you ship.
- Stackage publishes snapshots: sets of package versions that build together
  with one GHC. Try `import: https://www.stackage.org/lts/cabal.config` in a
  throwaway `cabal.project`.

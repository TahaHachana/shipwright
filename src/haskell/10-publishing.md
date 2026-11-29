# Stage 10 — Packaging & publishing

<div class="stage-goal">

**Goal:** a unique package name, complete metadata, a source distribution you
have inspected and tested, a **package candidate** on Hackage, and your package
used by a separate project.

**Why it matters:** a Hackage release is permanent: a version can never be
uploaded twice or deleted. Package candidates are Hackage's rehearsal space: you
can upload them as often as you like, and they show you the real package page,
documentation and build report before anything is public.

</div>

## Task 10.1 — A unique name

Package names on Hackage are first-come, first-served, and `slug` is taken.
Rename the *package* to `yourhandle-slug`, but keep the *module* `Text.Slug`
and the executable `slug`.

- [ ] `cabal build all` works after the rename
- [ ] `slug --version` still works

<details class="hint">
<summary>Hint 1 — what has the package's name in it</summary>

The `name` field and the file name (`yourhandle-slug.cabal`), the dependencies on
the library (`build-depends: yourhandle-slug`), the test suite's
`build-tool-depends: yourhandle-slug:slug`, and `mainFromCabal` in the doctests.
Module names are independent of the package name: users still
`import Text.Slug`.

</details>

<details class="hint">
<summary>Hint 2 — what broke</summary>

cabal generates `Paths_<package>`, with dashes turned into underscores: the
module is now `Paths_yourhandle_slug`.

</details>

## Task 10.2 — Metadata

Add what Hackage displays and users search for: `description` (Haddock markup,
paragraphs separated by a line with a single `.`), `category`, `homepage`,
`bug-reports`, `copyright`, and a `source-repository head` stanza. Switch the
README's instructions to `cabal install yourhandle-slug` and
`build-depends: yourhandle-slug ^>=0.1`.

- [ ] `cabal check` reports no errors or warnings

<details class="hint">
<summary>Hint 1</summary>

`cabal check` is the linter for package descriptions: Hackage runs the same
checks on upload and rejects the errors. Categories are free-form, but reuse the
ones on [Hackage's package list](https://hackage.haskell.org/packages/) so people
find you.

</details>

## Task 10.3 — Build and inspect the source distribution

A Hackage package *is* a source tarball: users download it and build it on their
machine. Build it, look inside, and make sure the tests work from it, because
Stackage and Linux distributions run them from there.

- [ ] `cabal sdist` creates `dist-newstyle/sdist/yourhandle-slug-0.1.0.0.tar.gz`
- [ ] the tarball contains `test/data/vectors.json`
- [ ] the tests pass when run from the unpacked tarball

<details class="hint">
<summary>Hint 1 — what goes in</summary>

cabal includes the source files of every component, the `license-file`, and the
`extra-doc-files`. Any other file needs `extra-source-files`: the vectors that
your tests read are the classic omission.

</details>

<details class="hint">
<summary>Hint 2 — testing the tarball</summary>

The tarball has no `cabal.project`, so the GHC version and the environment
files for the doctests have to be passed on the command line:

```sh
tar -xzf dist-newstyle/sdist/yourhandle-slug-0.1.0.0.tar.gz -C /tmp
cd /tmp/yourhandle-slug-0.1.0.0
cabal build all --enable-tests -w ghc-9.10.3 --write-ghc-environment-files=always
cabal test all -w ghc-9.10.3 --write-ghc-environment-files=always
```

</details>

<details class="solution">
<summary>Solution for 10.1–10.3</summary>

The top of `yourhandle-slug.cabal`:

```text
{{#include ../../solutions/haskell/10-publishing/yourhandle-slug.cabal:1:32}}
```

```console
$ cabal check
No errors or warnings could be found in the package.
$ cabal sdist
Wrote tarball sdist to
.../dist-newstyle/sdist/yourhandle-slug-0.1.0.0.tar.gz
$ tar -tzf dist-newstyle/sdist/yourhandle-slug-0.1.0.0.tar.gz
yourhandle-slug-0.1.0.0/app/Main.hs
yourhandle-slug-0.1.0.0/CHANGELOG.md
yourhandle-slug-0.1.0.0/doctests/Main.hs
yourhandle-slug-0.1.0.0/LICENSE
yourhandle-slug-0.1.0.0/README.md
yourhandle-slug-0.1.0.0/src/Text/Slug.hs
yourhandle-slug-0.1.0.0/src/Text/Slug/Internal.hs
yourhandle-slug-0.1.0.0/test-cli/Main.hs
yourhandle-slug-0.1.0.0/test/data/vectors.json
...
yourhandle-slug-0.1.0.0/yourhandle-slug.cabal
```

</details>

## Task 10.4 — Upload a package candidate

1. Create an account on [Hackage](https://hackage.haskell.org/users/register-request).
   New accounts must be added to the *uploaders* group by an admin: ask by email
   as the registration page explains, and expect it to take a few days.
2. Create an API token on your account page.
3. Upload the tarball as a **candidate**, then build and upload its documentation.

- [ ] `https://hackage.haskell.org/package/yourhandle-slug-0.1.0.0/candidate` exists
- [ ] its page shows your README and the documentation of `Text.Slug`

<details class="solution">
<summary>Solution</summary>

`cabal upload` uploads a candidate unless you add `--publish`:

```sh
cabal sdist
cabal upload --token "$HACKAGE_TOKEN" dist-newstyle/sdist/yourhandle-slug-0.1.0.0.tar.gz

cabal haddock lib:yourhandle-slug --haddock-for-hackage
cabal upload --token "$HACKAGE_TOKEN" --documentation dist-newstyle/yourhandle-slug-0.1.0.0-docs.tar.gz
```

Keep the token out of the repository and your shell history: read it into the
variable with `read -rs HACKAGE_TOKEN`. Found a mistake? Fix it and upload the
candidate again. Candidates can be replaced until you publish.

</details>

## Task 10.5 — Be your own first user

Create a separate project `blog-permalinks` that prints slugified permalinks, and
use your package from it, two ways:

1. from your **local checkout**,
2. from **git**, pinned to a commit or tag.

Also install the CLI the way users will once it's released:
`cabal install exe:slug` from your checkout, then `slug --version` from
anywhere.

- [ ] `cabal run blog-permalinks` works with each source

<details class="hint">
<summary>Hint 1</summary>

Candidates are for looking at, not for depending on: cabal can't install from
them. Use the two sources from [stage 5](05-dependencies.md#task-55--dependencies-from-source):
a path in `packages:`, or a `source-repository-package`. The consumer's
`.cabal` file is the same either way: `build-depends: yourhandle-slug ^>=0.1`.

</details>

<details class="solution">
<summary>Solution</summary>

`blog-permalinks.cabal`:

```text
{{#include ../../solutions/haskell/consumer/blog-permalinks.cabal}}
```

`cabal.project`:

```text
{{#include ../../solutions/haskell/consumer/cabal.project}}
```

`Main.hs`:

```haskell
{{#include ../../solutions/haskell/consumer/Main.hs}}
```

```console
$ cabal run -v0 blog-permalinks
/blog/hello-world
/blog/creme-brulee-a-recipe
/blog/ghc-9-10-is-here
```

</details>

## Check your work

<div class="checkpoint">

From your `slug` project:

```sh
git add -A && git commit -m "Prepare the package for Hackage"
shipwright-verify haskell 10
```

</div>

## Going further

- Read the [Hackage upload guide](https://hackage.haskell.org/upload).
- Submit your package to [Stackage](https://github.com/commercialhaskell/stackage)
  once it's released: Stack users then get it in the next snapshot.
- Look at your candidate's *build report*: Hackage builds the documentation
  itself, but uploading it yourself (as above) means it's there immediately.

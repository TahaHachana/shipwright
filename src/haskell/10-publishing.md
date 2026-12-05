# Stage 10 — Packaging & publishing

<div class="stage-goal">

**Goal:** a unique package name, complete metadata, a source distribution and
documentation you have built, inspected and tested, and your package used by a
separate project.

**Why it matters:** a Hackage release is permanent: a version can never be
uploaded twice or deleted. Hackage also asks that packages "strive to provide
value for the community by being intended to be useful to others", and a
trustee approves every new uploader, so a learning project like this one
doesn't belong there. This book never publishes `slug` on Hackage: you'll do
everything up to the upload, which is all you need for a real package later.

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
`bug-reports`, `copyright`, and a `source-repository head` stanza. Update the
README's library instructions to `build-depends: yourhandle-slug ^>=0.1`, with a
`source-repository-package` to fetch it from git. Keep installing the CLI from
a clone: the package won't be on Hackage.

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

## Task 10.4 — Build the documentation for Hackage

Hackage shows two files for each version: the source tarball from task 10.3,
and a documentation tarball with the Haddock pages. Build the second one too,
and open it as a user would see it.

- [ ] `dist-newstyle/yourhandle-slug-0.1.0.0-docs.tar.gz` exists
- [ ] its `index.html` shows the documentation of `Text.Slug`, with working links
      to `base` and `text`

<details class="solution">
<summary>Solution</summary>

```sh
cabal haddock lib:yourhandle-slug --haddock-for-hackage
tar -xzf dist-newstyle/yourhandle-slug-0.1.0.0-docs.tar.gz -C /tmp
xdg-open /tmp/yourhandle-slug-0.1.0.0-docs/index.html    # macOS: open
```

`--haddock-for-hackage` writes links to other packages' documentation as
Hackage URLs, so they work once the pages are online.

</details>

<details class="hint">
<summary>Only if you already have Hackage upload rights — a package candidate</summary>

Hackage's rehearsal space is the **package candidate**: an upload you can
replace as often as you like, with the real package page, documentation and
build report, that nobody can depend on. Uploading one needs an account in the
*uploaders* group, which a trustee grants on request. Don't request it for this
book. If you already have it:

```sh
cabal upload --token "$HACKAGE_TOKEN" dist-newstyle/sdist/yourhandle-slug-0.1.0.0.tar.gz
cabal upload --token "$HACKAGE_TOKEN" --documentation dist-newstyle/yourhandle-slug-0.1.0.0-docs.tar.gz
```

`cabal upload` uploads a candidate unless you add `--publish`. Read the token
with `read -rs HACKAGE_TOKEN`, so it stays out of your shell history.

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

Your package isn't on Hackage, so use the two sources from [stage 5](05-dependencies.md#task-55--dependencies-from-source):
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
git add -A && git commit -m "Prepare the package for publishing"
shipwright-verify haskell 10
```

</div>

## Going further

- Read the [Hackage upload guide](https://hackage.haskell.org/upload).
- For a real package of your own, once it's on Hackage: submit it to
  [Stackage](https://github.com/commercialhaskell/stackage), and Stack users get
  it in the next snapshot.

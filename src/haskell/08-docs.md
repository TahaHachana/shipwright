# Stage 8 — Documentation & community files

<div class="stage-goal">

**Goal:** complete API documentation, a README that sells and teaches the
project, a changelog ready for the first release, and the files that tell people
how to contribute, how to behave, and how to report security issues.

**Why it matters:** documentation decides whether anyone ever uses your code.
Community files decide whether they ever contribute. See
[Open source hygiene](../common/open-source-hygiene.md).

</div>

## Task 8.1 — API docs

Build the documentation again and read it as a newcomer would. Haddock's
coverage report should still say 100% for both modules, but coverage isn't
quality: does the module header explain what a slug is? Does every function say
what happens at the edges (an empty text, a maximum length of 0)?

- [ ] `cabal haddock lib:slug` reports 100% for every module
- [ ] the generated page starts with an example you could copy

<details class="hint">
<summary>Hint 1</summary>

Haddock markup is not Markdown: `@code@` or `>>>` examples for code,
`'name'` links to an identifier, `"Module.Name"` links to a module, and
`[text](url)` is a link. See the
[Haddock markup reference](https://haskell-haddock.readthedocs.io/latest/markup.html).
Once the package is on Hackage, its documentation is built and hosted there
(stage 11 uploads it).

</details>

## Task 8.2 — Rewrite the README

Turn the stage 2 README into a real front page, in this order: name and pitch, a
one-line example, **Install the command-line tool**, **Use the command-line
tool** (a terminal session), **Use the library** (a Haskell example),
**Supported GHC versions**, **Contributing**, **License**. Also list
`README.md` in `extra-doc-files`, so it's part of the package (Hackage shows it
on the package page).

- [ ] every command and code block in the README actually works

<details class="hint">
<summary>Hint 1</summary>

For now, install instructions can use a clone: `cabal install exe:slug` in the
repository. You'll switch to Hackage in stage 10. Write the Haskell example as a
complete program with its `LANGUAGE` pragma and imports, so that it compiles
when copied, and try it: `cabal exec -- runghc Example.hs` runs a file with
access to your library.

</details>

<details class="solution">
<summary>Solution</summary>

````markdown
{{#include ../../solutions/haskell/08-docs/README.md}}
````

</details>

## Task 8.3 — Start a changelog

Replace the `CHANGELOG.md` that `cabal init` wrote with one in the
[Keep a Changelog](https://keepachangelog.com) format. Everything so far goes
under `## [Unreleased]`, grouped under `### Added`. Write for users, not as a
list of commits. Say which versioning scheme you follow: the PVP.

- [ ] `CHANGELOG.md` has an `## [Unreleased]` section describing the features
- [ ] it's listed in `extra-doc-files`, so Hackage shows it

<details class="solution">
<summary>Solution</summary>

````markdown
{{#include ../../solutions/haskell/08-docs/CHANGELOG.md}}
````

</details>

## Task 8.4 — Contributing, conduct, security

Add:

- `CONTRIBUTING.md`: how to report bugs, set up the environment (container and
  native, with the tool versions), enable the hooks, and the checks to run
  before a pull request,
- `CODE_OF_CONDUCT.md`: adopt the Contributor Covenant, with a contact address,
- `SECURITY.md`: supported versions and a **private** reporting channel.

Then enable **Private vulnerability reporting** in your GitHub repository
(Settings → Code security).

- [ ] all three files exist
- [ ] GitHub's *Insights → Community Standards* page is (almost) all green

<details class="hint">
<summary>Hint 1</summary>

GitHub can generate a Code of Conduct from a template on the Community Standards
page. Make sure the contact address is one you actually read. Haskell packages
with security issues can also be reported to the
[Haskell Security Response Team](https://github.com/haskell/security-advisories),
which publishes advisories for Hackage packages.

</details>

<details class="solution">
<summary>Solution</summary>

`CONTRIBUTING.md`:

````markdown
{{#include ../../solutions/haskell/08-docs/CONTRIBUTING.md}}
````

`SECURITY.md`:

````markdown
{{#include ../../solutions/haskell/08-docs/SECURITY.md}}
````

`CODE_OF_CONDUCT.md`:

````markdown
{{#include ../../solutions/haskell/08-docs/CODE_OF_CONDUCT.md}}
````

```sh
git add -A && git commit -m "Add contributor documentation and changelog"
git push
```

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify haskell 8
```

</div>

## Going further

- Test the README's example: [markdown-unlit](https://hackage.haskell.org/package/markdown-unlit)
  compiles the Haskell blocks of a Markdown file as a test suite.
- Add `@since 0.1.0.0` annotations to your exports. Haddock shows them, and
  they tell users which version they need.
- Write an `ARCHITECTURE.md` once a project grows past a few modules.

# Git and GitHub for maintainers

You probably already use `add`, `commit` and `push`. This chapter covers the
habits that make a repository pleasant for *other people*.

## One-time setup

```sh
git config --global user.name  "Your Name"
git config --global user.email "you@example.com"
git config --global init.defaultBranch main
git config --global core.excludesFile ~/.config/git/ignore   # personal ignores
```

Put files that only *your* tools create (`.DS_Store`, editor swap files,
`.idea/`) in that global ignore file. A project's `.gitignore` should only list
what the *project's* build produces.

To show which email appears on public commits, GitHub gives you a private
`ID+username@users.noreply.github.com` address under **Settings → Emails**.

## Commits that tell a story

A good commit is **one logical change** with a message that explains it:

```text
Add --max option to limit slug length

Long titles produce unwieldy URLs. The new option cuts the slug at the
last word boundary that fits, or mid-word if a single word is too long.

Fixes #12
```

- **Subject line**: imperative mood ("Add", "Fix", "Remove"), ≤ 50–72
  characters, no trailing period. Read it as *"If applied, this commit will…"*.
- **Body** (optional): *why*, not *how*. The diff already shows how.
- **Trailers**: `Fixes #12` closes the issue when merged; `Co-authored-by:` credits
  pair work.

Some projects use [Conventional Commits](https://www.conventionalcommits.org)
(`feat:`, `fix:`, `docs:`), which allows tools to generate changelogs and choose
version bumps automatically. It's a fine choice. Pick one style and write it down
in `CONTRIBUTING.md`.

## Branches and pull requests

Even when you are the only maintainer, work on branches and merge through pull
requests:

```sh
git switch -c add-max-option
# ... commits ...
git push -u origin add-max-option
gh pr create --fill        # or use the link git prints
```

You get CI on the change *before* it reaches `main`, a written record of why
something changed, and the workflow your contributors will use. Name branches
after what they do (`fix-unicode-truncation`), not after people.

## Protect `main`

In **Settings → Rules → Rulesets**, create a ruleset for the default branch that:

- requires a pull request before merging,
- requires status checks (your CI jobs) to pass,
- blocks force pushes and deletion.

The result is a `main` that always builds, so anyone can clone and use it at any
time.

## Tags

Tags mark releases. Use **annotated** tags: they are full objects with a
tagger, date and message, and can be signed. Lightweight tags are just names.

```sh
git tag -a v0.1.0 -m "v0.1.0"
git push origin v0.1.0         # tags are not pushed by default
git show v0.1.0
```

Signing tags (`git tag -s`, with a GPG or SSH key) lets users verify that a release
came from you. GitHub shows a **Verified** badge.

## The `gh` CLI

[GitHub CLI](https://cli.github.com) does most web-UI tasks from the terminal:

```sh
gh auth login
gh repo create slug --public --source . --push
gh pr create --fill
gh pr checks --watch
gh release create v0.1.0 --notes-file notes.md
```

It is preinstalled on GitHub Actions runners, which makes it handy in workflows
too.

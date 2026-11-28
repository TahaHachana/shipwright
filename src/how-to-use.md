# How to use this book

## Pick a track, follow the stages

Read [the specification](spec/slug.md) once, skim the **Background** chapters (or
come back to them when a stage links there), then start stage 1 of a track. Stages
build on each other: each one starts from the state the previous one left your
repository in.

## Anatomy of a stage

Every stage page has the same shape:

1. **Goal** — one sentence saying what you will have at the end, and *why it
   matters* in an open source project.
2. **Tasks** — numbered steps (`3.1`, `3.2`, …). Each one says what to do and ends
   with a checklist that says when you are done. Try it on your own first.
3. **Hints** — collapsed blocks. Open them one at a time when you are stuck; the
   first hint is a nudge, the last one is close to the answer.

   <details class="hint">
   <summary>Hint 1 — like this</summary>

   Hints never spoil more than they need to.

   </details>

4. **Solution** — the complete reference solution, also collapsed.

   <details class="solution">
   <summary>Solution — like this</summary>

   Solutions show the exact files and commands. The code you see is copied from
   the [`solutions/`](https://github.com/TahaHachana/shipwright/tree/main/solutions)
   directory of this book's repository, which is built and tested by CI on every
   change. So it really works.

   </details>

5. **Check your work** — a `shipwright-verify` command to run.
6. **Going further** — optional extras and links to the official docs.

## Installing the checker

`shipwright-verify` is a small Bash script that inspects your project. It checks
that files exist, runs your build and tests, compares your library's output with the
official test vectors, and checks your git history and tags. Install it by cloning
this book's repository:

```sh
git clone --depth 1 https://github.com/TahaHachana/shipwright ~/.local/share/shipwright
echo 'export PATH="$HOME/.local/share/shipwright/verify:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

Then, from the root of **your** project:

```console
$ shipwright-verify rust 3
Shipwright · rust · stage 03
project: /home/you/src/slug

API & docs
  ✔ lib.rs denies missing docs
  ✔ pub fn slugify exists
  ...
All 7 checks passed. On to the next stage!
```

A failed check tells you what is wrong and usually how to fix it. Warnings (`!`)
never fail a stage; they flag things the checker can't see, like whether your CI
run on GitHub is green.

> **Running inside a container?** The checker must run where your toolchain is.
> If you use the dev container from stage 1, run the two commands above *inside* the
> container (`devcontainer exec --workspace-folder . bash`). Re-run them if you
> rebuild the container, or put them in your
> [dotfiles](common/devcontainers.md#bring-your-own-editor-and-dotfiles).

To update the checker later: `git -C ~/.local/share/shipwright pull`.

## Conventions

- `YOUR-USER` stands for your GitHub username and `yourhandle` for the unique
  prefix you will give your packages. Replace them wherever they appear.
- `$` at the start of a line is your shell prompt: type what follows, not the `$`.
  Lines without it are output.
- Commit at least once per stage. Small commits with clear messages are part of
  what this book teaches. The checker reminds you when you have uncommitted
  changes.

## Found a mistake?

Every page has an edit button (top right) that takes you to its source on GitHub.
Issues and pull requests are welcome. This book is an open source project too.

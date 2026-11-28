# Shipwright

> *A shipwright builds ships. This book is about building **and launching** them.*

Most programming tutorials stop when the code works. Real open source projects
start there. Between "it runs on my machine" and "people depend on it" there is a
long list of skills nobody teaches explicitly:

- an environment that anyone can reproduce in one command,
- a repository that strangers can understand, clone and contribute to,
- tests that prove the code works — and keep proving it,
- automation that checks every change before it lands,
- packages that others can install from a registry *or* build from source,
- releases with version numbers that mean something, changelogs and binaries,
- the routine of maintaining all of the above.

**Shipwright teaches that list, hands-on.** You will build one small, real project
and take it all the way from an empty directory to a tagged, published release on
GitHub and in your language's package registry.

## Not a language course

You should already be able to write basic programs in the language of the track
you pick. We won't explain loops or structs. Instead every track explains the
*ecosystem*: how that community sets up environments, lays out projects, manages
dependencies, tests, documents, packages and releases — and why.

## One project, many languages

Every track builds the same thing: **`slug`**, a library and command-line tool
that turns text into URL-friendly slugs:

```text
"Crème Brûlée: a recipe!"  ->  creme-brulee-a-recipe
```

It is small enough that the code never gets in the way, yet it has everything a
real project needs: a public API, edge cases worth testing, a third-party
dependency, a CLI, and users who will want to install it. Because the
[specification](spec/slug.md) and its test vectors are shared, you can do the Rust
track, then the Go track, and compare how two communities solve the same problems.

| Track   | Status       |
|---------|--------------|
| Rust    | ✅ complete  |
| C       | ✅ complete  |
| C++     | ✅ complete  |
| Go      | ✅ complete  |
| Haskell | 🚧 planned   |
| F#      | ✅ complete  |
| Python  | ✅ complete  |
| V       | 🚧 planned   |

## Learning by doing

Each track is a sequence of **stages**. Each stage is a short list of tasks with
hints you can reveal one at a time, a full reference solution, and a
`shipwright-verify` command that checks your work, in the spirit of CodeCrafters.
[How to use this book](how-to-use.md) explains the format.

## What you need

- A computer running Linux, macOS or Windows (with WSL 2).
- Git, and a GitHub account.
- A container engine — [Podman](https://podman.io) or Docker — for the isolated
  environments. Every track also explains how to work without containers.
- Any editor. The book never assumes one: Helix, Vim, Emacs, VS Code and friends
  all work.

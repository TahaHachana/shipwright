# Contributing to Shipwright

Thanks for helping! Fixes to typos, broken links, outdated tool versions and
unclear hints are always welcome. Open a pull request directly. For larger
changes (a new stage, a new track), open an issue first so we can agree on the
shape.

## Repository layout

```text
src/                  the book (mdbook); src/spec/ holds the shared spec + vectors
solutions/<track>/    one full project snapshot per stage, NN-<name>/
verify/               shipwright-verify, lib.sh, and <track>/stage-NN.sh checks
.github/workflows/    builds the book; builds, tests and verifies every snapshot
```

## Working on the book

```sh
cargo install mdbook
mdbook serve --open
```

Code shown in stage pages is pulled from `solutions/` with mdbook's `include`
directive, never pasted, so CI tests everything the reader sees.

## Rules for solutions and checks

- Each `solutions/<track>/NN-*` is a **complete** project: the previous stage plus
  exactly that stage's changes.
- Every snapshot passes its own stage's checks:
  `cd solutions/rust/05-dependencies && SHIPWRIGHT_CI=1 ../../../verify/shipwright-verify rust 5`.
- Every stage's checks **fail** on the previous snapshot. Otherwise the stage
  checks nothing new. CI enforces both.
- Snapshots that include `vectors.json` must keep it byte-identical to
  `src/spec/vectors.json`.
- Checks that need git history, a remote or GitHub must be skipped when
  `SHIPWRIGHT_CI=1` (use `in_ci`, `check_tracked`, `warn_uncommitted`).

## Adding a language track

1. Read the [spec](https://tahahachana.github.io/shipwright/spec/slug.html) and the whole Rust track. Your track mirrors
   its twelve stages and page template: goal box, numbered tasks with
   checklists, `details.hint` blocks from nudge to near-answer, a
   `details.solution` block, a checkpoint, and "Going further".
2. Teach the ecosystem's *own* conventions. Don't translate Rust habits.
3. Add `solutions/<lang>/NN-*`, `verify/<lang>/stage-NN.sh` (plus an optional
   `verify/<lang>/common.sh`), and the pages under `src/<lang>/`.
4. Extend `.github/workflows/solutions.yml` with a job for your track.
5. Replace the "coming soon" entry in `src/SUMMARY.md` and the track table in
   `src/introduction.md`.

## Style

- Second person, present tense, short sentences. Explain *why* before *how*.
- Prefer terminal commands over UI clicks. Never assume an editor.
- Pin tool versions in solutions; mention how to find newer ones.

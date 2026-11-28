# Stage 12 — Maintenance

<div class="stage-goal">

**Goal:** automated dependency updates, issue and pull request templates, and one
full maintenance cycle, from a feature request to the 0.2.0 release.

**Why it matters:** releasing 0.1.0 is the beginning. Most of a project's life is
maintenance: updating dependencies, triaging issues, reviewing changes, cutting
releases. See [Open source hygiene](../common/open-source-hygiene.md#maintainer-habits).

</div>

## Task 12.1 — Dependabot

Add `.github/dependabot.yml` that updates the uv lockfile weekly (minor and
patch updates grouped into one PR) and GitHub Actions monthly.

- [ ] *Insights → Dependency graph → Dependabot* lists both ecosystems

<details class="solution">
<summary>Solution</summary>

```yaml
{{#include ../../solutions/python/12-maintenance/.github/dependabot.yml}}
```

Dependabot understands `uv.lock` directly (ecosystem `uv`). Updates to your
`dependencies` ranges stay your decision: the lockfile moves, the published
requirement `anyascii>=0.3.3` doesn't.

</details>

## Task 12.2 — Templates

Add issue forms (bug report, feature request), an issue template `config.yml`
that sends security reports to private reporting, and a pull request template.

- [ ] "New issue" on GitHub offers your forms

<details class="solution">
<summary>Solution</summary>

They're the same as in the [Rust track](../rust/12-maintenance.md#task-122--templates),
with Python versions in the placeholders. The pull request checklist:

```markdown
{{#include ../../solutions/python/12-maintenance/.github/pull_request_template.md}}
```

</details>

## Task 12.3 — The maintenance loop

A user writes: *"I always pass `--sep _` in my scripts. Could I set it once?"*
Go through the full loop:

1. **Issue**: open it with your feature form, label it, decide:
   `SLUG_SEP` and `SLUG_MAX` environment variables as defaults, options win.
2. **Branch**: `git switch -c env-defaults`.
3. **Change**: implement it, test it (your shell's variables must not affect the
   tests), mention it in `--help`, add a changelog line.
4. **Pull request** with `Closes #<n>`. Wait for green CI and merge.
5. **Release**: a new feature in 0.x → **0.2.0** (`uv version --bump minor`).
   Date the changelog, tag, push.

- [ ] `SLUG_SEP=_ slug "a b"` prints `a_b`, and `--sep` still wins
- [ ] release `v0.2.0` exists

<details class="hint">
<summary>Hint 1 — inject the environment</summary>

Give `main` an `environ` parameter that defaults to `os.environ`. Tests pass a
plain dict, so they're isolated from your shell *by construction*. (The
alternative, `monkeypatch.delenv` in every test, is easy to forget.)

</details>

<details class="hint">
<summary>Hint 2 — precedence with argparse</summary>

`parser.set_defaults(sep=...)` before `parse_args` gives exactly "environment
unless the option is given". Validate the variables with the same `type`
functions as the options, and report errors with `parser.error()` (exit code 2),
naming the variable.

</details>

<details class="solution">
<summary>Solution</summary>

The new parts of `src/slug/cli.py`:

```python
{{#include ../../solutions/python/12-maintenance/src/slug/cli.py:70:}}
```

```sh
gh issue create --title "Set default separator via environment" --label enhancement
git switch -c env-defaults
# ... edit, test ...
git commit -am "Read SLUG_SEP and SLUG_MAX as defaults" && git push -u origin env-defaults
gh pr create --fill --body "Closes #1"
gh pr checks --watch && gh pr merge --squash --delete-branch
git switch main && git pull
uv version --bump minor        # 0.1.0 -> 0.2.0, and updates uv.lock
# date the changelog section, then:
git commit -am "Release 0.2.0" && git push
git tag -a v0.2.0 -m "v0.2.0" && git push origin v0.2.0
```

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify python 12
```

</div>

## You shipped it 🎉

You took a Python package from an empty directory to a maintained release: a
pinned interpreter, a typed API, tests and doctests, strict linting and typing, CI
across five Python versions, a rehearsed TestPyPI upload, trusted publishing with
attestations, and a maintenance routine.

Compare with the other tracks you did: where did Python need *more* care (names,
licenses, the index), and where did uv make it as smooth as Cargo?

# Continuous integration

**Continuous integration (CI)** runs your checks automatically on every push and
pull request, on clean machines. It is how an open source project stays healthy
when many people change it:

- contributors find out within minutes whether their change breaks anything,
- reviewers see "✔ all checks passed" before reading a line,
- `main` stays releasable, because nothing merges red.

## GitHub Actions in five minutes

Workflows are YAML files in `.github/workflows/`. A **workflow** is triggered by
**events** and contains **jobs**. Each job runs on a fresh virtual machine (a
**runner**) and executes **steps**: shell commands (`run:`) or reusable
**actions** (`uses:`).

```yaml
name: CI
on:
  push:
    branches: [main]
  pull_request:

permissions:
  contents: read

jobs:
  test:
    runs-on: ${{ matrix.os }}
    strategy:
      matrix:
        os: [ubuntu-latest, macos-latest, windows-latest]
    steps:
      - uses: actions/checkout@v7
      - run: make test
```

Key ideas:

- **Matrix**: one job definition, many combinations (OSes, language versions).
  Cross-platform bugs (path separators, line endings, case-insensitive file
  systems) are common, so test where your users run.
- **Least privilege**: `permissions: contents: read` at the top. Grant
  `contents: write` only to the job that creates releases.
- **Caching**: dependencies and build artifacts can be cached between runs. Each
  track uses its ecosystem's cache action.
- **Concurrency**: cancel outdated runs when a new commit is pushed to the same
  branch.
- **Pin actions** to a major version (`@v7`) at least. Security-sensitive projects
  pin to a full commit SHA and let Dependabot update it.

## What to run

From fastest to slowest, so failures show up early:

1. **Formatting check**: style debates are settled by a tool, not in review.
2. **Linting**: catches bugs and non-idiomatic code.
3. **Build** on all supported platforms.
4. **Tests**: unit, integration, documentation examples.
5. **Minimum supported version** of the language/toolchain, if you promise one.
6. **Docs build**, **packaging dry run**, **license/security audits**.

Everything CI runs should also be runnable locally with one command. CI is a
safety net, not the only place checks happen.

## Validating workflows locally

[`actionlint`](https://github.com/rhysd/actionlint) catches YAML and expression
mistakes before you push. [`act`](https://github.com/nektos/act) can run
workflows in local containers, which helps for quick iterations, though it is not a
perfect replica of GitHub's runners.

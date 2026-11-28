# Stage 8 — Documentation & community files

<div class="stage-goal">

**Goal:** XML documentation shipped with the library, a README that serves F# and
C# users, a changelog ready for the first release, and the files that tell people
how to contribute and report security issues.

**Why it matters:** your README becomes your nuget.org page, and the XML docs
become the tooltips in every user's editor. Community files decide whether people
contribute. See [Open source hygiene](../common/open-source-hygiene.md).

</div>

## Task 8.1 — XML docs

`GenerateDocumentationFile` (set in stage 2) writes `Slug.xml` next to the DLL
from your `///` comments. Editors show it on hover, and it ships in the package
(stage 10).

- [ ] `bin/Debug/net10.0/Slug.xml` contains a member for each public function

## Task 8.2 — Rewrite the README

Turn the stage 2 README into a real front page: name and pitch, an example,
**Use the CLI**, **Use the library** with an **F#** and a **C#** example,
**Supported platforms** (the .NET and FSharp.Core floors), **Contributing**,
**License**. Until stage 10 the CLI can only be run from a clone.

- [ ] both code examples actually compile

<details class="solution">
<summary>Solution</summary>

````markdown
{{#include ../../solutions/fsharp/08-docs/README.md}}
````

</details>

## Task 8.3 — Changelog and community files

Create `CHANGELOG.md` ([Keep a Changelog](https://keepachangelog.com)),
`CONTRIBUTING.md` (tool restore, hooks, the checks), `CODE_OF_CONDUCT.md`, and
`SECURITY.md`. Enable **Private vulnerability reporting** in the repository
settings.

- [ ] GitHub's *Insights → Community Standards* page is (almost) all green

<details class="solution">
<summary>Solution</summary>

`CHANGELOG.md`:

````markdown
{{#include ../../solutions/fsharp/08-docs/CHANGELOG.md}}
````

`CONTRIBUTING.md`:

````markdown
{{#include ../../solutions/fsharp/08-docs/CONTRIBUTING.md}}
````

`CODE_OF_CONDUCT.md` and `SECURITY.md` are the same as in the
[Rust track](../rust/08-docs.md#task-84--contributing-conduct-security).

```sh
git add -A && git commit -m "Add contributor documentation and changelog"
git push
```

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify fsharp 8
```

</div>

## Going further

- Generate an API reference website from your XML docs with
  [fsdocs](https://fsprojects.github.io/FSharp.Formatting/), which can also turn
  `.fsx` scripts into executable tutorials.

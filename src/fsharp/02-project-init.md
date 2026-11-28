# Stage 2 — Git repository & project layout

<div class="stage-goal">

**Goal:** a git repository with a .NET solution containing a library project and a
CLI project, shared settings in `Directory.Build.props`, a license and a README,
pushed to GitHub.

**Why it matters:** a solution and its projects are what every .NET tool and
contributor works from. Settings repeated in each project file drift apart over
time. `Directory.Build.props` keeps them in one place.

</div>

## Task 2.1 — Initialize the repository

Create a git repository on branch `main`, with a `.gitignore` for .NET build
output and an `.editorconfig`.

- [ ] `.gitignore` ignores `bin/` and `obj/`

<details class="solution">
<summary>Solution</summary>

```sh
git init -b main
```

`.gitignore`:

```gitignore
{{#include ../../solutions/fsharp/02-project-init/.gitignore}}
```

`.editorconfig`:

```ini
{{#include ../../solutions/fsharp/02-project-init/.editorconfig}}
```

(`dotnet new gitignore` writes a long, Visual Studio-oriented one. Prefer a short
file you understand.)

</details>

## Task 2.2 — License it

.NET projects mostly use MIT. Add the full text as `LICENSE`.

- [ ] `LICENSE` contains the full text

## Task 2.3 — Create the solution and projects

```text
slug/
├── Slug.slnx
├── src/
│   ├── Slug/Slug.fsproj          ← library
│   └── Slug.Cli/Slug.Cli.fsproj  ← console app, references the library
└── (tests/ in stage 4)
```

- [ ] `dotnet sln list` shows both projects
- [ ] `dotnet run --project src/Slug.Cli` runs

<details class="hint">
<summary>Hint 1</summary>

`dotnet new sln`, `dotnet new classlib -lang F#`, `dotnet new console -lang F#`,
`dotnet sln add`, and `dotnet add <project> reference <other project>`. .NET 10
writes the new XML solution format, `.slnx`, which is much easier to read and
merge than the old `.sln`.

</details>

<details class="hint">
<summary>Hint 2 — two gotchas</summary>

The templates write files starting with a UTF-8 byte order mark. Harmless, but
your `.editorconfig` says `utf-8`, so strip it. And don't name the CLI's assembly
`slug`: NuGet compares names case-insensitively and restore fails with
"Ambiguous project name". The command name comes from the tool package in stage 10.

</details>

## Task 2.4 — Share settings

Move what every project needs (target framework, version, authors, license,
XML documentation) into `Directory.Build.props` at the root. MSBuild imports it
automatically into every project below it.

- [ ] the `.fsproj` files contain only what is specific to each project
- [ ] `dotnet build` succeeds

<details class="solution">
<summary>Solution</summary>

`Directory.Build.props`:

```xml
{{#include ../../solutions/fsharp/02-project-init/Directory.Build.props}}
```

`src/Slug/Slug.fsproj`:

```xml
{{#include ../../solutions/fsharp/02-project-init/src/Slug/Slug.fsproj}}
```

`src/Slug.Cli/Slug.Cli.fsproj`:

```xml
{{#include ../../solutions/fsharp/02-project-init/src/Slug.Cli/Slug.Cli.fsproj}}
```

Note the `<Compile Include>` items: **F# compiles files in the order listed**,
and a file can only use what comes before it. It's a feature: dependencies
always flow one way.

</details>

## Task 2.5 — README, commit, publish

Write a short `README.md`, commit, and push to a new public GitHub repository.
Update the dev container's `postCreateCommand` to also run `dotnet restore`.

- [ ] `git remote get-url origin` points to your repository

<details class="solution">
<summary>Solution</summary>

```sh
git add -A
git commit -m "Create solution with library and CLI projects"
gh auth login
gh repo create slug --public --source . --push
```

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify fsharp 2
```

</div>

## Going further

- `dotnet new editorconfig` generates a large .NET-specific `.editorconfig`. Read
  it to see what the C# tooling can enforce.

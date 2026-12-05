# Stage 1 — Development environment

<div class="stage-goal">

**Goal:** a project directory with a `global.json` that selects which .NET SDK
builds the project.

**Why it matters:** .NET developers often have several SDKs installed side by
side. Without a `global.json`, `dotnet` silently uses the newest one, and a
contributor's build can differ from yours or CI's.

</div>

Read [Isolated environments](../common/environments.md) first if toolchain
pinning is new to you.

## Task 1.1 — Install the tools

Install the [.NET 10 SDK](https://dot.net) and the
[GitHub CLI](https://cli.github.com) (`gh`), which you'll use from stage 2 on.

- [ ] `dotnet --list-sdks` lists a 10.0 SDK
- [ ] `gh --version` prints a version

<details class="hint">
<summary>Hint 1 — installing</summary>

On Linux, use your distribution's `dotnet-sdk-10.0` package, or Microsoft's
[`dotnet-install.sh`](https://learn.microsoft.com/dotnet/core/tools/dotnet-install-script),
which installs into `~/.dotnet` without root and can install several SDKs side
by side: `./dotnet-install.sh --channel 10.0`.

</details>

<details class="hint">
<summary>Hint 2 — telemetry</summary>

The .NET CLI collects usage data by default. `DOTNET_CLI_TELEMETRY_OPTOUT=1`
turns it off and `DOTNET_NOLOGO=1` hides the first-run banner. Export both in
your shell profile.

</details>

## Task 1.2 — Pin the SDK

Create a directory `slug` (your repository from now on) with a `global.json`
that requires a .NET 10 SDK, from the first 10.0 release on.

- [ ] `dotnet --version` in the project directory prints a 10.0 SDK

<details class="hint">
<summary>Hint 1 — SDK versions are unusual</summary>

SDK versions look like `10.0.404`: major `10`, minor `0`, then a **feature band**
(`4xx`, the hundreds) and a patch (`04`). Feature bands can add features, and
patches only fix things. `rollForward` in `global.json` says which installed SDKs
are acceptable: `latestPatch` (same band), `latestFeature` (any band of 10.0),
`disable` (exactly this one)…

</details>

<details class="hint">
<summary>Hint 2</summary>

`dotnet new globaljson --sdk-version 10.0.100 --roll-forward latestFeature`
writes the file. See [global.json overview](https://learn.microsoft.com/dotnet/core/tools/global-json).

</details>

<details class="solution">
<summary>Solution</summary>

```sh
mkdir slug && cd slug
dotnet new globaljson --sdk-version 10.0.100 --roll-forward latestFeature
dotnet --version
```

`global.json`:

```json
{{#include ../../solutions/fsharp/01-dev-environment/global.json}}
```

`latestFeature` with `10.0.100` means "any 10.0 SDK", which suits a library:
contributors can use whatever 10.0 SDK they have. An application might prefer
`latestPatch`, staying inside one feature band. Stage 9 adds a CI job proving
that 10.0.100 really works.

</details>

## Check your work

<div class="checkpoint">

Install the checker (see [How to use this book](../how-to-use.md#installing-the-checker)),
then from the project root:

```sh
shipwright-verify fsharp 1
```

</div>

## Going further

- `dotnet --list-sdks` shows every SDK installed. Try a `global.json` asking for
  one you don't have, and read the error.
- For editor support, [FsAutoComplete](https://github.com/ionide/FsAutoComplete)
  is the F# language server: `dotnet tool install -g fsautocomplete`.

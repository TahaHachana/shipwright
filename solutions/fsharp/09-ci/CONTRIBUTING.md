# Contributing to slug

Thanks for taking the time to contribute! Bug reports, documentation fixes and
code are all welcome.

## Reporting bugs and asking for features

Open an issue. For bugs, include the exact input, the command or code you ran,
what you expected and what you got, plus `slug --version` and `dotnet --version`.

## Development setup

The easiest way to get the right tools is the dev container:

```sh
devcontainer up --workspace-folder .
devcontainer exec --workspace-folder . bash
```

Or install the [.NET 10 SDK](https://dot.net); `global.json` selects a
compatible SDK. Then restore the local tools (Fantomas) and packages:

```sh
dotnet tool restore
dotnet restore
git config core.hooksPath .githooks
```

## Before you open a pull request

```sh
dotnet fantomas .                # format
dotnet build                     # warnings are errors
dotnet test
```

- Keep pull requests focused: one fix or feature per PR.
- Add tests for any behaviour you change.
- Add a line under `## [Unreleased]` in `CHANGELOG.md` for user-visible changes.
- Package versions live in `Directory.Packages.props`; commit the updated
  `packages.lock.json` files with any change to them.
- Write commit messages in the imperative mood: "Add --max option", not "Added…".

## Changing the slug rules

The expected behaviour is defined by the shared test vectors in
`tests/Slug.Tests/data/vectors.json`. If you change a rule, change the vectors in
the same pull request and explain why.

## License

By contributing, you agree that your contributions will be licensed under the
MIT license.

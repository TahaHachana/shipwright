# Open source hygiene

The files and habits that turn a public repository into a project people trust
and contribute to. GitHub's **Insights → Community Standards** page checks most
of them for you.

## The files

| File | Purpose |
|------|---------|
| `README.md` | What it is, why you'd want it, how to install and use it, the license. The front page of your project. |
| `LICENSE` | The legal permission to use the code. See [licensing](licensing.md). |
| `CHANGELOG.md` | What changed in each release, for users. See [changelogs](semver-and-changelogs.md#changelogs). |
| `CONTRIBUTING.md` | How to set up, test, and submit changes; the conventions you expect. |
| `CODE_OF_CONDUCT.md` | Expected behaviour and how to report problems. The [Contributor Covenant](https://www.contributor-covenant.org) is the usual choice. |
| `SECURITY.md` | How to report vulnerabilities **privately**. Enable GitHub's private vulnerability reporting. |
| `.github/ISSUE_TEMPLATE/` | Forms that ask reporters for the information you need. |
| `.github/pull_request_template.md` | A checklist for contributors. |

## A README that works

Readers decide in seconds. In order:

1. **Name and one-line description**, plus badges (CI status, latest version,
   docs) if they're useful.
2. **A tiny example** showing the core use, before any prose.
3. **Installation**, with copy-pasteable commands.
4. **Usage**: the common cases. Link to full API docs for the rest.
5. **Project status / supported versions**.
6. **Contributing** and **License** sections.

## Supply-chain basics

Your users run your code and everything it depends on.

- **Commit lockfiles** for applications, and know your ecosystem's rule for
  libraries.
- **Audit dependencies** for known vulnerabilities and license problems in CI.
- **Automate updates** with Dependabot or Renovate, so updating is a routine
  review and not a yearly crisis.
- **Protect secrets**: registry tokens go in CI secrets (or better, use
  *trusted publishing* with OIDC, where the registry supports it), never in the
  repository.
- **Enable 2FA** on GitHub and on every registry account.
- **Publish checksums** (and ideally signatures or provenance attestations) for
  release artifacts.

## Maintainer habits

- **Triage regularly**: label new issues (`bug`, `enhancement`, `question`,
  `good first issue`), ask for missing information, close what is out of scope,
  and say why.
- **Be kind, be clear**: a short "thanks, I'll look at this next week" beats
  silence.
- **Say no** to features that don't fit. Every feature is maintenance forever.
- **Deprecate before removing**: mark old APIs deprecated for at least one
  release, with a pointer to the replacement.
- **Document the bus factor**: write down how to release, so someone else can.

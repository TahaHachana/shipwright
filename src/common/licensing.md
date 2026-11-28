# Choosing a license

**Without a license, your code is not open source.** Copyright law defaults to
"all rights reserved": people may look at your public repository, but legally
can't use, modify or redistribute it. A license is what grants those rights.

*This chapter is practical guidance, not legal advice.*

## The common choices

| License | Kind | In one sentence |
|---------|------|-----------------|
| **MIT** | Permissive | Do anything, keep the copyright notice, no warranty. |
| **Apache-2.0** | Permissive | Like MIT, plus an explicit patent grant and rules for stating changes. |
| **BSD-3-Clause** | Permissive | Like MIT, plus "don't use my name to promote your product". |
| **MPL-2.0** | Weak copyleft | Modified *files* must stay open; can be combined with closed code. |
| **LGPL-3.0** | Weak copyleft | Modified *library* must stay open; linking from closed code is allowed. |
| **GPL-3.0** | Strong copyleft | Anything distributed that includes your code must be GPL too. |

Permissive licenses maximize adoption. Copyleft licenses ensure improvements stay
open. Both are legitimate. [choosealicense.com](https://choosealicense.com)
walks you through the decision.

## Follow your ecosystem

Communities converge on defaults, and matching them removes friction for users who
must check licenses:

- **Rust**: dual `MIT OR Apache-2.0` (what the Rust project itself uses)
- **Go**: BSD-3-Clause or MIT
- **Python**: MIT, BSD or Apache-2.0
- **Haskell**: BSD-3-Clause
- **.NET / F#**: MIT
- **C / C++**: everything, often MIT, BSD, Apache-2.0 or (L)GPL

## Doing it right

1. Put the **full license text** in the repository root: `LICENSE`, or one file
   per license (`LICENSE-MIT`, `LICENSE-APACHE`) when dual licensing.
2. Declare it in your package metadata with an
   [SPDX expression](https://spdx.org/licenses/) such as `MIT`, `Apache-2.0`
   or `MIT OR Apache-2.0`, so registries and tools can read it.
3. Say it in the README, including how contributions are licensed. Without a
   statement, contributors keep their copyright on their changes under unclear
   terms.
4. Make sure the license text ends up **in your published packages** too. Both MIT
   and Apache require that it travels with the code.

## Your dependencies' licenses

Everything you depend on has a license, and it applies to what you ship. Before
adding a dependency, check that its license is compatible with yours. For example,
a GPL dependency in an MIT library would effectively make your users' projects
GPL. Most ecosystems have tools that audit this automatically (`cargo deny`,
`pip-licenses`, `go-licenses`…). The tracks show them.

# Stage 8 — Documentation & community files

<div class="stage-goal">

**Goal:** a documented header (including what throws), a README with the vcpkg
workflow and a C++ example, the man page, a changelog, and the community files.

**Why it matters:** see [the C track's stage 8](../c/08-docs.md). For C++
libraries, *exception specifications* are part of the contract: document which
functions throw what.

</div>

Follow [the C track's stage 8](../c/08-docs.md). The man page is identical,
since the CLI behaves the same. Specific to C++:

- document exceptions in the header with `@throws`,
- the README explains how to build with vcpkg (`VCPKG_ROOT`, presets),
- `CONTRIBUTING.md` explains that new dependencies go into `vcpkg.json`.

- [ ] the README's C++ example compiles with `-Wall -Wextra -Werror`

<details class="solution">
<summary>Solution</summary>

````markdown
{{#include ../../solutions/cpp/08-docs/README.md}}
````

</details>

## Check your work

<div class="checkpoint">

```sh
git add -A && git commit -m "Add documentation, man page and changelog"
shipwright-verify cpp 8
```

</div>

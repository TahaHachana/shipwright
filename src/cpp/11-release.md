# Stage 11 — Releasing

<div class="stage-goal">

**Goal:** version 0.1.0 released with a source tarball, **CLI** binaries for Linux,
macOS and Windows, and checksums. The library itself reaches users through the
vcpkg port.

**Why it matters:** a C++ library in a zip isn't useful: it depends on other
packages, compiler versions and standard libraries. The program is: it links
everything it needs, and only depends on the system's C++ runtime.

</div>

Follow [the C track's stage 11](../c/11-release.md), with two changes:

1. the binary archives install only the **`cli` component**:
   `cmake --install build/release --component cli --prefix <dir>`,
2. the version also lives in `ports/slug/vcpkg.json`: the workflow checks that it
   matches `project(VERSION)` and the tag.

- [ ] the release has a source tarball, three CLI archives and `SHA256SUMS`

<details class="solution">
<summary>Solution</summary>

`.github/workflows/release.yml`:

```yaml
{{#include ../../solutions/cpp/11-release/.github/workflows/release.yml}}
```

After the release, put the real tag and SHA512 in `ports/slug/portfile.cmake`, and
consider submitting the port to the vcpkg registry.

</details>

## Check your work

<div class="checkpoint">

```sh
shipwright-verify cpp 11
```

</div>

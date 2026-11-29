# Haskell-specific helpers for the verify scripts. Sourced after lib.sh.

# cabal_file: the package description in this directory ("" if none).
cabal_file() { compgen -G '*.cabal' | head -n 1; }

# cabal_field <field>: the value of a top-level field of the .cabal file.
cabal_field() {
    local file
    file="$(cabal_file)"
    [[ -n "$file" ]] || return 0
    sed -n "s/^$1:[[:space:]]*//p" "$file" | head -n 1
}

package_name() { cabal_field name; }
package_version() { cabal_field version; }

# pinned_ghc: the version in cabal.project's `with-compiler: ghc-X.Y.Z` line.
pinned_ghc() {
    sed -n 's/^with-compiler:[[:space:]]*ghc-\([0-9.]*\)[[:space:]]*$/\1/p' cabal.project 2>/dev/null | head -n 1
}

check_cabal_package() {
    if [[ -n "$(cabal_file)" ]]; then
        pass "$(cabal_file) found (package $(package_name))"
    else
        fail "no .cabal file here" "run shipwright-verify from your project's root directory"
        summary
    fi
}

# cabal_stanza <header-regex>: the lines of the first stanza whose header
# matches, e.g. '^library$' or '^executable +slug$'. Stanzas end at the next
# line that isn't indented.
cabal_stanza() {
    awk -v want="$1" '
        /^[^[:space:]]/ { if (inside) exit; inside = ($0 ~ want); next }
        inside
    ' "$(cabal_file)" 2>/dev/null
}

# build_depends <header-regex>: the dependencies of a stanza, one per line.
build_depends() {
    cabal_stanza "$1" | awk '
        /^[[:space:]]*build-depends:/ { inside = 1; sub(/^[[:space:]]*build-depends:/, ""); print; next }
        inside && /^[[:space:]]*[A-Za-z-]+:/ { inside = 0 }
        inside && /^[[:space:]]*$/ { inside = 0 }
        inside
    ' | tr ',' '\n' | sed 's/^[[:space:]]*//; s/[[:space:]]*$//' | grep -v '^$'
}

# depends_on <header-regex> <package-regex>
depends_on() { build_depends "$1" | grep -Eq "^($2)([[:space:]<>=^]|$)"; }

# check_haddock <component>: Haddock builds, and documents every exported item.
check_haddock() {
    local log="$SHIPWRIGHT_TMP/haddock.log"
    check_run "cabal haddock $1" "fix the errors above" cabal haddock "$1"
    cp "$SHIPWRIGHT_TMP/run.log" "$log"
    if ! grep -Eq '^ *[0-9]+% \(' "$log"; then
        fail "Haddock printed no coverage report" "run: cabal haddock $1"
    elif grep -E '^ *[0-9]+% \(' "$log" | grep -vq '^ *100% '; then
        fail "some exported items have no documentation" "add a -- | comment to each of them:"
        printf '%s' "$DIM"; grep -E '^ *[0-9]+% \(' "$log" | grep -v '^ *100% ' | sed 's/^ */      │ /'; printf '%s' "$RESET"
    else
        pass "every exported item is documented"
    fi
}

# build_and_test: builds everything (the doctests need the environment file
# that a finished build writes), then runs every test suite. The output of
# the tests is kept in $TEST_LOG.
TEST_LOG="$SHIPWRIGHT_TMP/test.log"
build_and_test() {
    check_run "cabal build all --enable-tests" "fix the build errors above" \
        cabal build all --enable-tests
    check_run "cabal test all" "fix the failing tests above" \
        cabal test all --enable-tests --test-show-details=direct
    cp "$SHIPWRIGHT_TMP/run.log" "$TEST_LOG"
}

# probe_spec <description> <unicode: 0|1>
# Runs a small program against your library, inside your own project (with
# its compiler and dependencies), that checks the official spec vectors.
probe_spec() {
    local desc="$1" unicode="$2"
    check_run "$desc" "the lines above show which spec cases your library gets wrong" \
        bash -c 'cabal build -v0 "lib:$1" &&
                 ghc="$(cabal path -v0 --output-format=key-value | sed -n "s/^compiler-path: //p")" &&
                 SHIPWRIGHT_VECTORS="$2" SHIPWRIGHT_UNICODE="$3" cabal exec -v0 -- "$ghc" -v0 -e main "$4"' \
        _ "$(package_name)" "$SHIPWRIGHT_ROOT/src/spec/vectors.json" "$unicode" \
        "$SHIPWRIGHT_ROOT/verify/haskell/probe/Probe.hs"
}

# build_cli: builds the `slug` executable and sets SLUG_BIN to its path.
build_cli() {
    check_run "the slug executable builds (cabal build exe:slug)" \
        "name the executable component slug: executable slug" \
        cabal build exe:slug
    SLUG_BIN="$(cabal list-bin -v0 exe:slug 2>/dev/null)"
}

# run_slug [args...]: run the built CLI with a clean environment for our variables.
run_slug() { env -u SLUG_SEP -u SLUG_MAX "$SLUG_BIN" "$@"; }

# haskell_sources: the .hs files of the project, outside build directories.
haskell_sources() {
    find . -name '*.hs' -not -path './dist-newstyle/*' -not -path './.git/*' | sort
}

# check_changelog_version <version>: a dated section and a link for it.
check_changelog_version() {
    local version="$1" re="${1//./\\.}"
    check_grep CHANGELOG.md "^## \\[$re\\] - [0-9]{4}-[0-9]{2}-[0-9]{2}" \
        "CHANGELOG.md has a dated section for $version" "## [$version] - YYYY-MM-DD"
    check_grep CHANGELOG.md "^\\[$re\\]: " "the $version heading links to the release"
}

# check_release_tag <version>: annotated, matching the .cabal file, pushed,
# with a GitHub release.
check_release_tag() {
    local version="$1" tag="v$1" file
    file="$(cabal_file)"
    if in_ci; then
        skip "git tag checks"
        return
    fi
    if ! git rev-parse -q --verify "refs/tags/$tag" >/dev/null; then
        fail "tag $tag does not exist" "git tag -a $tag -m \"$tag\" && git push origin $tag"
        return
    fi
    if [[ "$(git cat-file -t "$tag")" == tag ]]; then pass "$tag is an annotated tag"
    else fail "$tag is a lightweight tag" "delete it and recreate it with git tag -a"; fi
    if git show "$tag:./$file" 2>/dev/null | grep -Eq "^version:[[:space:]]+${version//./\\.}[[:space:]]*$"; then
        pass "the tagged commit has version $version in $file"
    else
        fail "the tagged commit's $file is not version $version" "bump, commit, then tag"
    fi
    if git ls-remote --exit-code --tags origin "$tag" >/dev/null 2>&1; then pass "$tag is pushed to origin"
    else fail "$tag is not on origin" "git push origin $tag"; fi
    if command -v gh >/dev/null; then
        check_run "GitHub release $tag exists" "watch the Release workflow in the Actions tab" gh release view "$tag"
    else
        skip "GitHub release (gh not installed)"
    fi
}

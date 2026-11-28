# Python-specific helpers for the verify scripts. Sourced after lib.sh.

# toml_table <file> <table>: the lines of one [table], without the header.
toml_table() {
    awk -v want="[$2]" '
        /^\[/ { inside = ($0 == want); next }
        inside
    ' "$1" 2>/dev/null
}

# project_field <key>: a string field of [project] in pyproject.toml
project_field() {
    toml_table pyproject.toml project | sed -n "s/^$1 *= *\"\\([^\"]*\\)\".*/\\1/p" | head -n 1
}

check_python_project() {
    if [[ -f pyproject.toml ]]; then
        pass "pyproject.toml found ($(project_field name))"
    else
        fail "no pyproject.toml here" "run shipwright-verify from your project's root directory"
        summary
    fi
}

# probe_spec <description> <unicode: 0|1>
# Runs the official vectors from the Shipwright spec against your package,
# inside your project's own environment.
probe_spec() {
    check_run "$1" "the lines above show which spec cases your slugify gets wrong" \
        env SHIPWRIGHT_VECTORS="$SHIPWRIGHT_ROOT/src/spec/vectors.json" SHIPWRIGHT_UNICODE="$2" \
        uv run --quiet python "$SHIPWRIGHT_ROOT/verify/python/probe.py"
}

# run_slug [args...]: run the installed `slug` command with a clean environment
# for our variables.
run_slug() { env -u SLUG_SEP -u SLUG_MAX uv run --quiet slug "$@"; }

# changelog_version: the newest released version in CHANGELOG.md ("" if none)
changelog_version() {
    sed -n 's/^## \[\([0-9][0-9.]*[0-9]\)\] - .*/\1/p' CHANGELOG.md 2>/dev/null | head -n 1
}

# check_annotated_tag <tag>: exists, annotated, and pushed to origin
check_annotated_tag() {
    local tag="$1"
    if in_ci; then skip "tag $tag"; return; fi
    if ! git rev-parse -q --verify "refs/tags/$tag" >/dev/null; then
        fail "tag $tag does not exist" "git tag -a $tag -m \"$tag\" && git push origin $tag"
        return
    fi
    if [[ "$(git cat-file -t "$tag")" == tag ]]; then pass "$tag is an annotated tag"
    else fail "$tag is a lightweight tag" "delete it and recreate it with git tag -a"; fi
    if git ls-remote --exit-code --tags origin "$tag" >/dev/null 2>&1; then pass "$tag is pushed to origin"
    else fail "$tag is not on origin" "git push origin $tag"; fi
}

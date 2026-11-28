# Go-specific helpers for the verify scripts. Sourced after lib.sh.

# module_path: the module path declared in go.mod
module_path() { sed -n 's/^module[[:space:]]\{1,\}//p' go.mod 2>/dev/null | head -n 1; }

# gomod_directive <name>: the value of a one-line go.mod directive (go, toolchain)
gomod_directive() { sed -n "s/^$1[[:space:]]\\{1,\\}//p" go.mod 2>/dev/null | head -n 1; }

check_go_module() {
    if [[ -f go.mod ]]; then
        pass "go.mod found (module $(module_path))"
    else
        fail "no go.mod here" "run shipwright-verify from your project's root directory"
        summary
    fi
}

# probe_spec <description> <unicode: 0|1>
# Builds a throwaway module that depends on your package (through a replace
# directive) and runs the official vectors from the Shipwright spec against it.
probe_spec() {
    local desc="$1" unicode="$2" dir="$SHIPWRIGHT_TMP/probe" mod
    mod="$(module_path)"
    mkdir -p "$dir"
    sed "s|\"MODULE_PATH\"|\"$mod\"|" "$SHIPWRIGHT_ROOT/verify/go/probe/main.go" >"$dir/main.go"
    cat >"$dir/go.mod" <<GOMOD
module shipwright-probe

go 1.26.0

require $mod v0.0.0

replace $mod => $PWD
GOMOD
    check_run "$desc" "the lines above show which spec cases your package gets wrong" \
        env SHIPWRIGHT_VECTORS="$SHIPWRIGHT_ROOT/src/spec/vectors.json" SHIPWRIGHT_UNICODE="$unicode" \
        bash -c 'cd "$1" && go mod tidy && go run .' _ "$dir"
}

# build_cli: builds ./cmd/slug and sets SLUG_BIN to the binary.
build_cli() {
    SLUG_BIN="$SHIPWRIGHT_TMP/slug"
    check_run "the slug command builds (go build ./cmd/slug)" \
        "put the command's package main in cmd/slug/" \
        go build -o "$SLUG_BIN" ./cmd/slug
}

# run_slug [args...]: run the built CLI with a clean environment for our variables.
run_slug() { env -u SLUG_SEP -u SLUG_MAX "$SLUG_BIN" "$@"; }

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

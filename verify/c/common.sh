# C-specific helpers for the verify scripts. Sourced after lib.sh.

# FetchContent downloads are cached here, across checks and stages.
SHIPWRIGHT_CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/shipwright/fetchcontent"
BUILD="$SHIPWRIGHT_TMP/build"

check_cmake_project() {
    if [[ -f CMakeLists.txt ]]; then
        pass "CMakeLists.txt found"
    else
        fail "no CMakeLists.txt here" "run shipwright-verify from your project's root directory"
        summary
    fi
}

# configure_and_build: a fresh Debug build of the reader's project in $BUILD.
configure_and_build() {
    check_run "cmake configures the project" "fix the CMake errors above" \
        cmake -S . -B "$BUILD" -DCMAKE_BUILD_TYPE=Debug -DFETCHCONTENT_BASE_DIR="$SHIPWRIGHT_CACHE"
    check_run "cmake --build" "fix the build errors above" cmake --build "$BUILD" --parallel
}

# slug_binary: path of the built CLI (empty if not found).
slug_binary() {
    find "$BUILD" -maxdepth 3 \( -name slug -o -name slug.exe \) -type f 2>/dev/null | head -n 1
}

# run_slug [args...]: run the built CLI with a clean environment for our variables.
run_slug() { env -u SLUG_SEP -u SLUG_MAX "$SLUG_BIN" "$@"; }

# probe_spec <description> <unicode: 0|1>
# Builds a small program against your library (add_subdirectory) and runs the
# official vectors from the Shipwright spec through it.
probe_spec() {
    local desc="$1" unicode="$2" unicode_flag=OFF
    [[ "$unicode" == 1 ]] && unicode_flag=ON
    check_run "$desc" "the lines above show which spec cases your library gets wrong" \
        bash -c 'cmake -S "$1/verify/c/probe" -B "$2" -DREADER_DIR="$3" -DVECTORS="$1/src/spec/vectors.json" \
                     -DUNICODE="$4" -DFETCHCONTENT_BASE_DIR="$5" >/dev/null &&
                 cmake --build "$2" --parallel >/dev/null && "$2/probe"' \
        _ "$SHIPWRIGHT_ROOT" "$SHIPWRIGHT_TMP/probe" "$PWD" "$unicode_flag" "$SHIPWRIGHT_CACHE"
}

# project_version: the VERSION in project(...)
project_version() {
    sed -n 's/^[[:space:]]*VERSION[[:space:]]\{1,\}\([0-9][0-9.]*\).*/\1/p' CMakeLists.txt | head -n 1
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

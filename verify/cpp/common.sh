# C++-specific helpers for the verify scripts. Sourced after lib.sh.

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

# cmake_args: arguments every configure needs (vcpkg's toolchain once the
# project has a vcpkg.json).
cmake_args() {
    printf '%s\n' "-DFETCHCONTENT_BASE_DIR=$SHIPWRIGHT_CACHE"
    if [[ -f vcpkg.json ]]; then
        printf '%s\n' "-DCMAKE_TOOLCHAIN_FILE=${VCPKG_ROOT:-/vcpkg-root-not-set}/scripts/buildsystems/vcpkg.cmake"
    fi
}

check_vcpkg_root() {
    if [[ ! -f vcpkg.json ]]; then return; fi
    if [[ -n "${VCPKG_ROOT:-}" && -x "$VCPKG_ROOT/vcpkg" ]]; then
        pass "VCPKG_ROOT points to vcpkg ($VCPKG_ROOT)"
    else
        fail "VCPKG_ROOT is not set to a vcpkg installation" "see stage 5, task 5.1"
        summary
    fi
}

# configure_and_build [extra cmake args...]: a fresh Debug build in $BUILD.
configure_and_build() {
    check_vcpkg_root
    local args
    mapfile -t args < <(cmake_args)
    check_run "cmake configures the project" "fix the CMake errors above" \
        cmake -S . -B "$BUILD" -DCMAKE_BUILD_TYPE=Debug "${args[@]}" "$@"
    check_run "cmake --build" "fix the build errors above" cmake --build "$BUILD" --parallel
}

# slug_binary: path of the built CLI (empty if not found).
slug_binary() {
    find "$BUILD" -maxdepth 3 \( -name slug -o -name slug.exe \) -type f -not -path '*/vcpkg_installed/*' 2>/dev/null | head -n 1
}

# run_slug [args...]: run the built CLI with a clean environment for our variables.
run_slug() { env -u SLUG_SEP -u SLUG_MAX "$SLUG_BIN" "$@"; }

# probe_spec <description> <unicode: 0|1>
# Builds a small program against your library (add_subdirectory, with your
# vcpkg.json as the manifest) and runs the official vectors through it.
probe_spec() {
    local desc="$1" unicode_flag=OFF args
    [[ "$2" == 1 ]] && unicode_flag=ON
    mapfile -t args < <(cmake_args)
    [[ -f vcpkg.json ]] && args+=("-DVCPKG_MANIFEST_DIR=$PWD")
    check_run "$desc" "the lines above show which spec cases your library gets wrong" \
        bash -c 'probe="$1" build="$2"; shift 2
                 cmake -S "$probe" -B "$build" "$@" >/dev/null &&
                 cmake --build "$build" --parallel >/dev/null && "$build/probe"' \
        _ "$SHIPWRIGHT_ROOT/verify/cpp/probe" "$SHIPWRIGHT_TMP/probe" \
        -DREADER_DIR="$PWD" -DVECTORS="$SHIPWRIGHT_ROOT/src/spec/vectors.json" -DUNICODE="$unicode_flag" \
        "${args[@]}"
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

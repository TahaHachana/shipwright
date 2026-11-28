# Stage 10 — Packaging & publishing

check_cmake_project
check_vcpkg_root
prefix="$SHIPWRIGHT_TMP/prefix"
mapfile -t args < <(cmake_args)

section "Install (static)"
check_run "configure, build and install" "fix the errors above" bash -c '
    cmake -S . -B "$1" -DCMAKE_BUILD_TYPE=Release "${@:3}" >/dev/null &&
    cmake --build "$1" --parallel >/dev/null && cmake --install "$1" --prefix "$2" >/dev/null' \
    _ "$BUILD" "$prefix" "${args[@]}"
for f in include/slug/slug.hpp include/slug/slug_export.hpp; do
    if [[ -f "$prefix/$f" ]]; then pass "installs $f"; else fail "doesn't install $f" "see task 10.2"; fi
done
if compgen -G "$prefix/bin/slug*" >/dev/null; then pass "installs bin/slug"; else fail "doesn't install the slug program"; fi
config="$(find "$prefix" -name slugConfig.cmake | head -n 1)"
if [[ -n "$config" && -f "$(dirname "$config")/slugConfigVersion.cmake" ]]; then
    pass "installs a CMake package (slugConfig.cmake + version file)"
else
    fail "no CMake package installed" "install(EXPORT ...) and configure_package_config_file (task 10.3)"
fi
if [[ -n "$config" ]] && grep -q 'find_dependency(anyascii' "$config"; then
    pass "slugConfig.cmake finds anyascii for static users (find_dependency)"
else
    fail "slugConfig.cmake doesn't find_dependency(anyascii)" "a static libslug needs anyascii at link time (task 10.3)"
fi
check_grep CMakeLists.txt 'SLUG_BUILD_CLI' "the CLI can be switched off (for the vcpkg port)"

section "Used by another project"
consumer="$SHIPWRIGHT_TMP/consumer"
mkdir -p "$consumer"
cat >"$consumer/CMakeLists.txt" <<'CMAKE'
cmake_minimum_required(VERSION 3.25)
project(consumer LANGUAGES CXX)
find_package(slug CONFIG REQUIRED)
add_executable(consumer main.cpp)
target_link_libraries(consumer PRIVATE slug::slug)
CMAKE
cat >"$consumer/main.cpp" <<'CPP'
#include <iostream>
#include <slug/slug.hpp>
int main() {
    std::cout << slug::slugify("Hello World") << '\n';
    try { slug::Options{}.separator('x'); } catch (const slug::InvalidSeparator &) { return 0; }
    return 1;
}
CPP
installed="$(find "$BUILD/vcpkg_installed" -mindepth 1 -maxdepth 1 -type d ! -name vcpkg 2>/dev/null | head -n 1)"
check_output "find_package(slug) + slug::slug works (and its exception can be caught)" "hello-world" bash -c "
    cmake -S '$consumer' -B '$consumer/build' -DCMAKE_PREFIX_PATH='$prefix;$installed' >/dev/null &&
    cmake --build '$consumer/build' >/dev/null && '$consumer/build/consumer'"

section "The vcpkg port of slug"
check_file ports/slug/portfile.cmake "write the port you'll submit to vcpkg (task 10.4)"
check_grep ports/slug/portfile.cmake 'SLUG_BUILD_CLI=OFF' "the port builds just the library"
port_version="$(sed -n 's/.*"version" *: *"\([^"]*\)".*/\1/p' ports/slug/vcpkg.json 2>/dev/null | head -n 1)"
if [[ "$port_version" == "$(project_version)" ]]; then pass "the port's version matches project(VERSION)"
else fail "the port says ${port_version:-nothing}, CMakeLists.txt says $(project_version)" "keep them in sync"; fi

section "Shared library"
shared="$SHIPWRIGHT_TMP/shared"
check_run "builds with -DBUILD_SHARED_LIBS=ON" "fix the errors above" bash -c '
    cmake -S . -B "$1" -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON "${@:2}" >/dev/null &&
    cmake --build "$1" --parallel >/dev/null' _ "$shared" "${args[@]}"
lib="$(find "$shared" -maxdepth 2 -name 'libslug.so.*.*.*' | head -n 1)"
if [[ "$(uname)" == Linux && -n "$lib" ]] && command -v nm >/dev/null; then
    pass "the shared library is versioned ($(basename "$lib"))"
    leaked="$(nm -DC --defined-only "$lib" | awk '{$1="";$2=""; print}' | grep -vE '^ *(slug::|typeinfo|vtable|std::|__)' | tr '\n' ' ')"
    if [[ -z "${leaked// /}" ]]; then pass "only slug's API is exported"
    else fail "exports non-API symbols: $leaked" "hidden visibility everywhere, including the anyascii port"; fi
else
    skip "shared library checks (Linux with nm only)"
fi
warn_uncommitted

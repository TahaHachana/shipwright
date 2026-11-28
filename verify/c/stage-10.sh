# Stage 10 — Packaging & publishing

check_cmake_project
prefix="$SHIPWRIGHT_TMP/prefix"

section "Install (static)"
check_run "configure, build and install" "fix the errors above" bash -c "
    cmake -S . -B '$BUILD' -DCMAKE_BUILD_TYPE=Release -DFETCHCONTENT_BASE_DIR='$SHIPWRIGHT_CACHE' >/dev/null &&
    cmake --build '$BUILD' --parallel >/dev/null && cmake --install '$BUILD' --prefix '$prefix' >/dev/null"
for f in include/slug/slug.h include/slug/slug_export.h share/man/man1/slug.1; do
    if [[ -f "$prefix/$f" ]]; then pass "installs $f"; else fail "doesn't install $f" "see task 10.2"; fi
done
if compgen -G "$prefix/bin/slug*" >/dev/null; then pass "installs bin/slug"; else fail "doesn't install the slug program"; fi
config="$(find "$prefix" -name slugConfig.cmake | head -n 1)"
if [[ -n "$config" && -f "$(dirname "$config")/slugConfigVersion.cmake" ]]; then
    pass "installs a CMake package (slugConfig.cmake + version file)"
else
    fail "no CMake package installed" "install(EXPORT ...) and configure_package_config_file (task 10.3)"
fi
pc="$(find "$prefix" -name slug.pc | head -n 1)"
if [[ -n "$pc" ]]; then pass "installs a pkg-config file"; else fail "no slug.pc installed" "task 10.4"; fi
if compgen -G "$prefix/share/doc/slug/LICENSE*" >/dev/null && [[ "$(compgen -G "$prefix/share/doc/slug/LICENSE*" | wc -l)" -ge 2 ]]; then
    pass "installs both licenses (slug's and anyascii's)"
else
    fail "the installed docs lack a license" "anyascii's code is inside libslug: ship its LICENSE too"
fi

section "Used by another project"
consumer="$SHIPWRIGHT_TMP/consumer"
mkdir -p "$consumer"
cat >"$consumer/CMakeLists.txt" <<'CMAKE'
cmake_minimum_required(VERSION 3.25)
project(consumer LANGUAGES C)
find_package(slug REQUIRED)
add_executable(consumer main.c)
target_link_libraries(consumer PRIVATE slug::slug)
CMAKE
printf '#include <stdio.h>\n#include <slug/slug.h>\nint main(void) { char *s = slug_slugify("Hello World"); puts(s); slug_free(s); return 0; }\n' >"$consumer/main.c"
check_output "find_package(slug) + slug::slug works" "hello-world" bash -c "
    cmake -S '$consumer' -B '$consumer/build' -DCMAKE_PREFIX_PATH='$prefix' >/dev/null &&
    cmake --build '$consumer/build' >/dev/null && '$consumer/build/consumer'"
if command -v pkg-config >/dev/null && [[ -n "$pc" ]]; then
    check_output "pkg-config --cflags --libs slug works" "hello-world" bash -c "
        cc '$consumer/main.c' \$(PKG_CONFIG_PATH='$(dirname "$pc")' pkg-config --cflags --libs slug) -o '$consumer/pc' && '$consumer/pc'"
fi

section "Shared library"
shared="$SHIPWRIGHT_TMP/shared"
check_run "builds with -DBUILD_SHARED_LIBS=ON" "fix the errors above" bash -c "
    cmake -S . -B '$shared' -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DFETCHCONTENT_BASE_DIR='$SHIPWRIGHT_CACHE' >/dev/null &&
    cmake --build '$shared' --parallel >/dev/null"
lib="$(find "$shared" -maxdepth 2 -name 'libslug.so.*.*.*' | head -n 1)"
if [[ "$(uname)" == Linux && -n "$lib" ]] && command -v nm >/dev/null; then
    pass "the shared library is versioned ($(basename "$lib"))"
    exported="$(nm -D --defined-only "$lib" | awk '{print $3}' | grep -v '^slug_' | tr '\n' ' ')"
    if [[ -z "$exported" ]]; then pass "only slug_* symbols are exported"
    else fail "exports non-API symbols: $exported" "C_VISIBILITY_PRESET hidden, on every target compiled into libslug"; fi
else
    skip "shared library checks (Linux with nm only)"
fi
warn_uncommitted

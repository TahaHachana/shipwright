# Stage 5 — Using libraries

check_cmake_project

section "vcpkg manifest"
check_file vcpkg.json "vcpkg new --application, or write it (task 5.2)"
check_grep vcpkg.json '"builtin-baseline" *: *"[0-9a-f]{40}"' "vcpkg.json pins a baseline commit"
check_grep vcpkg.json '"anyascii"' "anyascii is a dependency"
check_grep vcpkg.json '"catch2"' "Catch2 comes from vcpkg"
if grep -Eq 'FetchContent_(Declare|MakeAvailable)' tests/CMakeLists.txt CMakeLists.txt 2>/dev/null; then
    fail "dependencies are still fetched with FetchContent" "use find_package(... CONFIG REQUIRED) with vcpkg (task 5.3)"
else
    pass "no FetchContent left: vcpkg provides the dependencies"
fi

section "The overlay port"
check_file ports/anyascii/portfile.cmake "anyascii isn't in vcpkg's registry: write a port (task 5.4)"
check_grep ports/anyascii/portfile.cmake 'SHA512 [0-9a-f]{128}' "the port pins the source by SHA512"
check_grep vcpkg.json 'overlay-ports' "vcpkg.json points vcpkg at the overlay ports"

section "Behaviour (all spec vectors, including Unicode)"
configure_and_build
probe_spec "the library matches the full spec" 1
check_run "ctest passes" "fix the failing tests above (did you remove the unicode skip?)" \
    ctest --test-dir "$BUILD" --output-on-failure
warn_uncommitted

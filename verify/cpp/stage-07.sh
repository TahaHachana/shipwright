# Stage 7 — Code quality

check_cmake_project
check_vcpkg_root

section "Configuration"
check_file CMakePresets.json "see task 7.1"
check_grep CMakePresets.json 'vcpkg\.cmake' "the presets use vcpkg's toolchain"
check_grep CMakePresets.json '"CMAKE_COMPILE_WARNING_AS_ERROR"' "a preset turns warnings into errors"
check_grep CMakePresets.json 'fsanitize=address' "a preset enables AddressSanitizer"
check_file .clang-format
check_file .clang-tidy
if grep -Eq -- '-Werror|/WX' CMakeLists.txt; then
    fail "CMakeLists.txt forces -Werror" "leave that to presets and CI: it breaks the builds of projects that use yours"
else
    pass "CMakeLists.txt doesn't force warnings-as-errors on users"
fi

section "Checks"
check_run "cmake --preset dev" "fix the errors above" cmake --preset dev
check_run "build with warnings as errors" "fix the warnings above" cmake --build --preset dev
check_run "ctest --preset dev" "fix the failing tests above" ctest --preset dev
if command -v uvx >/dev/null; then
    files="$(ls include/slug/*.hpp src/*.cpp src/*.hpp cli/*.cpp tests/*.cpp 2>/dev/null)"
    # shellcheck disable=SC2086
    check_run "clang-format (pinned) has nothing to change" "run clang-format -i with the pinned version" \
        uvx --quiet --from clang-format==23.1.5 clang-format --dry-run --Werror $files
    # shellcheck disable=SC2046
    check_run "clang-tidy (pinned) is happy" "fix the findings above, or justify disabling them in .clang-tidy" \
        uvx --quiet --from clang-tidy==23.1.4 clang-tidy -p build/dev $(ls src/*.cpp cli/*.cpp)
else
    fail "uvx is not installed" "install uv: it runs the pinned clang-format and clang-tidy"
fi

section "Git hook"
if [[ -x .githooks/pre-commit ]]; then pass ".githooks/pre-commit is executable"
else fail ".githooks/pre-commit is missing or not executable" "chmod +x .githooks/pre-commit"; fi
if in_ci; then skip "core.hooksPath"
elif [[ "$(git config core.hooksPath)" == .githooks ]]; then pass "git uses .githooks"
else fail "git is not using .githooks" "git config core.hooksPath .githooks"; fi
warn_uncommitted

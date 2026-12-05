# Stage 1 — Development environment

section "Toolchain"
check_run "a C++ compiler works (c++ --version)" "install GCC or Clang" c++ --version
version="$(cmake --version 2>/dev/null | sed -n 's/^cmake version \([0-9]*\.[0-9]*\).*/\1/p')"
if [[ -n "$version" ]] && [[ "$(printf '%s\n' 3.25 "$version" | sort -V | head -n 1)" == 3.25 ]]; then
    pass "CMake $version (3.25 or newer)"
else
    fail "CMake ${version:-is missing}: 3.25 or newer is needed" "install CMake from cmake.org, or: uv tool install cmake"
fi
check_run "uv is installed (stage 7 runs clang-format and clang-tidy with it)" \
    "https://docs.astral.sh/uv/getting-started/installation/" uv --version

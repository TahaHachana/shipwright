# Stage 9 — Continuous integration

check_cmake_project
ci=.github/workflows/ci.yml

section "Workflow"
check_file "$ci" "create it — see task 9.1"
check_grep "$ci" 'pull_request' "runs on pull requests"
check_grep "$ci" 'clang-format' "checks formatting"
check_grep "$ci" 'clang-tidy' "runs clang-tidy"
check_grep "$ci" 'windows-latest' "builds with MSVC on Windows"
check_grep "$ci" 'macos-latest' "builds on macOS"
check_grep "$ci" 'clang' "builds with Clang"
check_grep "$ci" 'asan|sanitize' "runs the sanitizers"
check_grep "$ci" 'cmake==3\.25' "tests the oldest supported CMake"
check_grep CMakePresets.json '"configuration"' "build and test presets name a configuration (needed by MSVC)"
if command -v actionlint >/dev/null; then
    check_run "actionlint is happy" "fix the problems above" actionlint "$ci"
else
    skip "actionlint (not installed)"
fi
check_grep README.md 'badge\.svg' "README shows a CI badge"
in_ci || warn "verify cannot see GitHub: open the Actions tab and make sure the run is green"
warn_uncommitted

# Stage 4 — Tests

check_dotnet_solution
tests=tests/Slug.Tests/Slug.Tests.fsproj

section "Test layout"
check_file "$tests" "dotnet new xunit -lang F# -n Slug.Tests -o tests/Slug.Tests"
if dotnet sln list 2>/dev/null | grep -q 'Slug.Tests.fsproj'; then pass "the test project is in the solution"
else fail "the test project is not in the solution" "dotnet sln add $tests"; fi
check_grep "$LIB_PROJECT" 'InternalsVisibleTo' "the library lets its tests see internal functions"
if cmp -s tests/Slug.Tests/data/vectors.json "$SHIPWRIGHT_ROOT/src/spec/vectors.json"; then
    pass "tests/Slug.Tests/data/vectors.json matches the official spec"
else
    fail "tests/Slug.Tests/data/vectors.json is missing or differs from the spec" "download it again (task 4.3) and don't edit it"
fi
check_grep "$tests" 'vectors.json.*CopyToOutputDirectory|CopyToOutputDirectory.*vectors.json' \
    "vectors.json is copied next to the test assembly"

section "Running the tests"
check_run "dotnet test" "fix the failing tests above" dotnet test --nologo --verbosity quiet
warn_uncommitted

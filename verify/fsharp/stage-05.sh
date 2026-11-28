# Stage 5 — Using libraries

check_dotnet_solution

section "Central package management"
check_grep Directory.Packages.props '<ManagePackageVersionsCentrally>true' "versions are managed centrally"
if grep -Eiq 'PackageVersion Include="(AnyAscii|Unidecode\.NET)"' Directory.Packages.props; then
    pass "a transliteration package has a central version"
else
    fail "no transliteration package in Directory.Packages.props" '<PackageVersion Include="AnyAscii" Version="0.3.3" />'
fi
if grep -Eq '<PackageReference [^>]*Version=' "$LIB_PROJECT" tests/Slug.Tests/Slug.Tests.fsproj 2>/dev/null; then
    fail "a PackageReference still has a Version" "move it to Directory.Packages.props"
else
    pass "projects reference packages without versions"
fi
check_grep Directory.Packages.props 'PackageVersion Include="FSharp.Core"' "FSharp.Core has an explicit, central version" \
    "with central package management, the implicit FSharp.Core reference has no version (task 5.3)"

section "Lock files"
check_grep Directory.Build.props '<RestorePackagesWithLockFile>true' "lock files are enabled"
check_file src/Slug/packages.lock.json "dotnet restore writes it"
check_tracked src/Slug/packages.lock.json "commit every packages.lock.json"
check_run "dotnet restore --locked-mode" "a lock file is out of date: run dotnet restore and commit" \
    dotnet restore --locked-mode --verbosity quiet

section "Behaviour (all spec vectors, including Unicode)"
probe_spec "slugify matches the full spec" 1
check_run "dotnet test" "fix the failing tests above (did you remove the Unicode filter?)" dotnet test --nologo --verbosity quiet
warn_uncommitted

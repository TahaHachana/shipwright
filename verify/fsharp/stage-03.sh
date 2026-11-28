# Stage 3 — The library

check_dotnet_solution

section "API & docs"
check_file src/Slug/Slug.fsi "a signature file declares the public API (task 3.2)"
if grep -n 'Compile Include="Slug.fsi"' "$LIB_PROJECT" >/dev/null &&
    (( $(grep -n 'Compile Include="Slug.fsi"' "$LIB_PROJECT" | cut -d: -f1) < $(grep -n 'Compile Include="Slug.fs"' "$LIB_PROJECT" | cut -d: -f1) )); then
    pass "Slug.fsi is compiled before Slug.fs"
else
    fail "Slug.fsi must come before Slug.fs in Slug.fsproj" "F# compiles files in order"
fi
check_grep src/Slug/Slug.fsi 'CompiledName\("Slugify"\)' "C# callers see Slugify (CompiledName)"
check_grep src/Slug/Slug.fsi '^///' "the public API has /// doc comments"
check_run "dotnet build" "fix the build errors above" dotnet build --nologo --verbosity quiet

section "Behaviour (spec vectors, ASCII only)"
probe_spec "slugify matches the spec for ASCII input" 0
warn_uncommitted

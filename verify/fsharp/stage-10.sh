# Stage 10 — Packaging & publishing

check_dotnet_solution

section "Package identity"
lib_id="$(msbuild_property "$LIB_PROJECT" PackageId)"
cli_id="$(msbuild_property "$CLI_PROJECT" PackageId)"
if [[ -n "$lib_id" && "$lib_id" != Slug ]]; then pass "the library has its own package ID ($lib_id)"
else fail "the library's package ID is '${lib_id:-?}'" "IDs are first come, first served: set PackageId, e.g. YourHandle.Slug"; fi
if [[ -n "$cli_id" && "$cli_id" != Slug.Cli ]]; then pass "the CLI has its own package ID ($cli_id)"
else fail "the CLI's package ID is '${cli_id:-?}'" "set PackageId, e.g. YourHandle.Slug.Cli"; fi
[[ "$(msbuild_property "$CLI_PROJECT" PackAsTool)" == true ]] && pass "the CLI packs as a .NET tool" ||
    fail "the CLI is not a .NET tool" "<PackAsTool>true</PackAsTool>"
[[ "$(msbuild_property "$CLI_PROJECT" ToolCommandName)" == slug ]] && pass "the tool command is 'slug'" ||
    fail "the tool command is not 'slug'" "<ToolCommandName>slug</ToolCommandName>"

section "Metadata"
for prop in Description PackageLicenseExpression RepositoryUrl PackageReadmeFile; do
    if [[ -n "$(msbuild_property "$LIB_PROJECT" "$prop")" ]]; then pass "$prop is set"
    else fail "$prop is not set" "see task 10.2"; fi
done
[[ "$(msbuild_property "$LIB_PROJECT" SymbolPackageFormat)" == snupkg ]] && pass "symbols ship as a .snupkg" ||
    fail "no symbol package" "<IncludeSymbols>true</IncludeSymbols> <SymbolPackageFormat>snupkg</SymbolPackageFormat>"

section "Pack"
feed="$SHIPWRIGHT_TMP/feed"
check_run "dotnet pack" "fix the errors above" dotnet pack --nologo --verbosity quiet --configuration Release --output "$feed"
nupkg="$(compgen -G "$feed/$lib_id.*.nupkg" | grep -v snupkg | head -n 1)"
if [[ -n "$nupkg" ]]; then
    contents="$(unzip -l "$nupkg" 2>/dev/null)"
    grep -q 'README.md' <<<"$contents" && pass "the package contains the README" || fail "the package has no README" "PackageReadmeFile, and pack README.md"
    grep -q 'lib/net10.0/Slug.xml' <<<"$contents" && pass "the package contains the XML docs" || fail "the package has no XML docs" "GenerateDocumentationFile"
    nuspec="$(unzip -p "$nupkg" '*.nuspec' 2>/dev/null)"
    core="$(sed -n 's/.*id="FSharp.Core" version="\([0-9]*\)\..*/\1/p' <<<"$nuspec" | head -n 1)"
    if [[ -n "$core" ]] && (( core <= 9 )); then pass "the package asks for a modest FSharp.Core (major $core)"
    else warn "the package requires FSharp.Core ${core:-?}.x" "every user then needs at least that version; prefer a lower bound such as 8.0.400"; fi
fi
if compgen -G "$feed/*.snupkg" >/dev/null; then pass "symbol packages were produced"; fi
check_run "the tool installs from the local feed and runs" "see task 10.4" \
    env NUGET_PACKAGES="$SHIPWRIGHT_TMP/nuget" \
    bash -c "dotnet tool install '$cli_id' --tool-path '$SHIPWRIGHT_TMP/tools' --add-source '$feed' >/dev/null && '$SHIPWRIGHT_TMP/tools/slug' --version"
warn_uncommitted

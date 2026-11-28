# F#-specific helpers for the verify scripts. Sourced after lib.sh.

export DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_NOLOGO=1 DOTNET_SKIP_FIRST_TIME_EXPERIENCE=1

LIB_PROJECT=src/Slug/Slug.fsproj
CLI_PROJECT=src/Slug.Cli/Slug.Cli.fsproj

# msbuild_property <project> <name>: an evaluated MSBuild property
msbuild_property() { dotnet msbuild "$1" -getProperty:"$2" 2>/dev/null | tr -d '\r'; }

check_dotnet_solution() {
    if compgen -G "*.slnx" >/dev/null || compgen -G "*.sln" >/dev/null; then
        pass "solution file found"
    else
        fail "no .slnx or .sln here" "run shipwright-verify from your solution's root directory"
        summary
    fi
}

# probe_spec <description> <unicode: 0|1>
# Builds a throwaway console project that references your library and runs
# the official vectors from the Shipwright spec against it.
probe_spec() {
    local desc="$1" unicode="$2" dir="$SHIPWRIGHT_TMP/probe"
    mkdir -p "$dir"
    cp "$SHIPWRIGHT_ROOT/verify/fsharp/probe/Program.fs" "$dir/"
    cat >"$dir/Probe.fsproj" <<XML
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    <OutputType>Exe</OutputType>
    <TargetFramework>net10.0</TargetFramework>
    <TreatWarningsAsErrors>false</TreatWarningsAsErrors>
  </PropertyGroup>
  <ItemGroup><Compile Include="Program.fs" /></ItemGroup>
  <ItemGroup><ProjectReference Include="$PWD/$LIB_PROJECT" /></ItemGroup>
</Project>
XML
    check_run "$desc" "the lines above show which spec cases your library gets wrong" \
        env SHIPWRIGHT_VECTORS="$SHIPWRIGHT_ROOT/src/spec/vectors.json" SHIPWRIGHT_UNICODE="$unicode" \
        dotnet run --project "$dir/Probe.fsproj"
}

# build_cli: builds the CLI once and sets SLUG_DLL.
build_cli() {
    SLUG_DLL="$SHIPWRIGHT_TMP/cli/Slug.Cli.dll"
    check_run "the CLI builds (dotnet build $CLI_PROJECT)" "fix the build errors above" \
        dotnet build "$CLI_PROJECT" --nologo --verbosity quiet --output "$SHIPWRIGHT_TMP/cli"
}

# run_slug [args...]: run the built CLI with a clean environment for our variables.
run_slug() { env -u SLUG_SEP -u SLUG_MAX dotnet "$SLUG_DLL" "$@"; }

# check_annotated_tag <tag>: exists, annotated, and pushed to origin
check_annotated_tag() {
    local tag="$1"
    if in_ci; then skip "tag $tag"; return; fi
    if ! git rev-parse -q --verify "refs/tags/$tag" >/dev/null; then
        fail "tag $tag does not exist" "git tag -a $tag -m \"$tag\" && git push origin $tag"
        return
    fi
    if [[ "$(git cat-file -t "$tag")" == tag ]]; then pass "$tag is an annotated tag"
    else fail "$tag is a lightweight tag" "delete it and recreate it with git tag -a"; fi
    if git ls-remote --exit-code --tags origin "$tag" >/dev/null 2>&1; then pass "$tag is pushed to origin"
    else fail "$tag is not on origin" "git push origin $tag"; fi
}

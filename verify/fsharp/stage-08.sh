# Stage 8 — Documentation & community files

check_dotnet_solution

section "Files"
check_grep CHANGELOG.md '^## \[Unreleased\]' "CHANGELOG.md has an [Unreleased] section" "follow keepachangelog.com"
check_file CONTRIBUTING.md
check_file CODE_OF_CONDUCT.md
check_file SECURITY.md
check_grep README.md '^```(console|sh|shell|bash)' "README shows how to use the CLI"
check_grep README.md '^```fsharp' "README shows how to use the library from F#"
check_grep README.md '^```csharp' "README shows how to use the library from C#"
check_grep README.md '^## License' "README has a License section"
check_grep CONTRIBUTING.md 'dotnet tool restore' "CONTRIBUTING explains how to restore the tools"

section "API docs"
check_run "the XML documentation file is generated" "set GenerateDocumentationFile to true" \
    bash -c "dotnet build '$LIB_PROJECT' --nologo --verbosity quiet --output '$SHIPWRIGHT_TMP/docs' && test -s '$SHIPWRIGHT_TMP/docs/Slug.xml'"
warn_uncommitted

# Stage 7 — Code quality

check_dotnet_solution

section "Tools and settings"
manifest="$(compgen -G "dotnet-tools.json" || compgen -G ".config/dotnet-tools.json")"
if [[ -n "$manifest" ]] && grep -q '"fantomas"' "$manifest"; then pass "Fantomas is a local tool ($manifest)"
else fail "no local tool manifest with fantomas" "dotnet new tool-manifest && dotnet tool install fantomas"; fi
check_grep Directory.Build.props '<TreatWarningsAsErrors>true' "warnings are errors"
check_grep Directory.Build.props '<WarnOn>.*1182' "unused variables are reported (warning 1182)"

section "Checks"
check_run "dotnet tool restore" "fix the tool manifest" dotnet tool restore
check_run "dotnet fantomas --check ." "run: dotnet fantomas ." dotnet fantomas --check .
check_run "dotnet build (warnings are errors)" "fix the warnings above" dotnet build --nologo --verbosity quiet

section "Git hook"
if [[ -x .githooks/pre-commit ]]; then pass ".githooks/pre-commit is executable"
else fail ".githooks/pre-commit is missing or not executable" "chmod +x .githooks/pre-commit"; fi
if in_ci; then skip "core.hooksPath"
elif [[ "$(git config core.hooksPath)" == .githooks ]]; then pass "git uses .githooks"
else fail "git is not using .githooks" "git config core.hooksPath .githooks"; fi
warn_uncommitted

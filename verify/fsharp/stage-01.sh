# Stage 1 — Development environment

section "Pinned SDK"
check_file global.json "dotnet new globaljson (task 1.2)"
check_grep global.json '"version" *: *"[0-9]+\.[0-9]+\.[0-9]+"' "global.json names an SDK version"
check_grep global.json '"rollForward" *:' "global.json says which newer SDKs are acceptable (rollForward)"
check_run "a matching SDK is installed (dotnet --version)" \
    "install an SDK that global.json accepts: https://dot.net" dotnet --version

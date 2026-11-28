# Stage 5 — Using libraries

check_go_module

section "Dependencies"
if grep -Eq '^[[:space:]]*(require[[:space:]]+)?github\.com/(anyascii/go|mozillazg/go-unidecode|rainycape/unidecode)[[:space:]]' go.mod; then
    pass "a transliteration module is required in go.mod"
else
    fail "no transliteration module in go.mod" "go get github.com/anyascii/go"
fi
if grep -Eq 'github\.com/(anyascii|mozillazg|rainycape)/[^ ]+ [^ ]+ // indirect' go.mod; then
    fail "the dependency is marked // indirect although you import it" "run: go mod tidy"
else
    pass "no stale // indirect marker"
fi
check_file go.sum "go mod tidy creates it"
check_tracked go.sum "commit go.sum together with go.mod"
check_run "go mod tidy has nothing to change" "run: go mod tidy" go mod tidy -diff
check_run "go mod verify" "your module cache was modified; run: go clean -modcache" go mod verify

section "Behaviour (all spec vectors, including Unicode)"
probe_spec "Make matches the full spec" 1
check_run "go test ./..." "fix the failing tests above (did you remove the t.Skip?)" go test ./...
warn_uncommitted

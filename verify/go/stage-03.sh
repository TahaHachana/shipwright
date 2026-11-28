# Stage 3 — The library

check_go_module

section "API & docs"
if grep -qs '^// Package slug ' ./*.go; then pass "the package has a doc comment"
else fail "no package doc comment" "start one file with // Package slug ... directly above package slug"; fi
check_grep slug.go '^func Make\(' "func Make exists"
check_grep slug.go '^func New\(' "func New exists"
check_grep slug.go '^type Slugifier ' "type Slugifier exists"
check_run "go vet ./..." "fix the problems above" go vet ./...

section "Behaviour (spec vectors, ASCII only)"
probe_spec "Make matches the spec for ASCII input" 0
warn_uncommitted

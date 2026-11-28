# Helpers shared by every verify script. Sourced, never executed.
# Each check prints one line and records a pass/fail; `summary` sets the exit code.

if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then
    BOLD=$'\e[1m' DIM=$'\e[2m' RED=$'\e[31m' GREEN=$'\e[32m' YELLOW=$'\e[33m' RESET=$'\e[0m'
else
    BOLD='' DIM='' RED='' GREEN='' YELLOW='' RESET=''
fi

PASSED=0 FAILED=0 WARNED=0
SHIPWRIGHT_TMP="$(mktemp -d)"
trap 'rm -rf "$SHIPWRIGHT_TMP"' EXIT

in_ci() { [[ "${SHIPWRIGHT_CI:-0}" == 1 ]]; }

section() { printf '\n%s%s%s\n' "$BOLD" "$1" "$RESET"; }

pass() { PASSED=$((PASSED + 1)); printf '  %s✔%s %s\n' "$GREEN" "$RESET" "$1"; }

# fail <message> [hint]
fail() {
    FAILED=$((FAILED + 1))
    printf '  %s✘%s %s\n' "$RED" "$RESET" "$1"
    [[ -n "${2:-}" ]] && printf '    %s↳ %s%s\n' "$DIM" "$2" "$RESET"
    return 0
}

# warn <message> [hint] — reported, but never fails the stage
warn() {
    WARNED=$((WARNED + 1))
    printf '  %s!%s %s\n' "$YELLOW" "$RESET" "$1"
    [[ -n "${2:-}" ]] && printf '    %s↳ %s%s\n' "$DIM" "$2" "$RESET"
    return 0
}

skip() { printf '  %s- %s (skipped)%s\n' "$DIM" "$1" "$RESET"; }

# check <description> <hint> <command...>: passes when the command succeeds (output hidden)
check() {
    local desc="$1" hint="$2"; shift 2
    if "$@" >/dev/null 2>&1; then pass "$desc"; else fail "$desc" "$hint"; fi
}

# check_file <path> [hint]
check_file() {
    if [[ -f "$1" ]]; then pass "$1 exists"; else fail "$1 is missing" "${2:-}"; fi
}

# check_grep <file> <extended-regex> <description> [hint]
check_grep() {
    if [[ -f "$1" ]] && grep -Eq -- "$2" "$1"; then pass "$3"; else fail "$3" "${4:-}"; fi
}

# check_run <description> <hint> <command...>: like `check`, but prints the
# tail of the command's output when it fails, so you can see why.
check_run() {
    local desc="$1" hint="$2" log; shift 2
    log="$SHIPWRIGHT_TMP/run.log"
    printf '  %s… %s%s' "$DIM" "$desc" "$RESET"
    if "$@" >"$log" 2>&1; then
        printf '\r\e[K' 2>/dev/null; pass "$desc"
    else
        printf '\r\e[K' 2>/dev/null; fail "$desc" "${hint}"
        printf '%s' "$DIM"; tail -n 20 "$log" | sed 's/^/      │ /'; printf '%s' "$RESET"
    fi
}

# check_output <description> <expected-stdout> <command...>
check_output() {
    local desc="$1" expected="$2" actual; shift 2
    actual="$("$@" 2>/dev/null)"
    if [[ "$actual" == "$expected" ]]; then
        pass "$desc"
    else
        fail "$desc" "expected $(printf '%q' "$expected"), got $(printf '%q' "$actual")"
    fi
}

# --- git ------------------------------------------------------------------

check_git_repo() {
    if in_ci; then skip "git repository"; return; fi
    if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        pass "inside a git repository"
    else
        fail "not a git repository" "run: git init -b main"
    fi
}

# warn_uncommitted: remind the reader to commit, without failing the stage
warn_uncommitted() {
    in_ci && return
    git rev-parse --is-inside-work-tree >/dev/null 2>&1 || return
    if [[ -n "$(git status --porcelain 2>/dev/null)" ]]; then
        warn "you have uncommitted changes" "commit your work for this stage: git add -A && git commit"
    else
        pass "working tree is clean (everything committed)"
    fi
}

# check_tracked <path> [hint]
check_tracked() {
    if in_ci; then skip "$1 is committed"; return; fi
    if git ls-files --error-unmatch -- "$1" >/dev/null 2>&1; then
        pass "$1 is committed"
    else
        fail "$1 is not committed" "${2:-git add $1 && git commit}"
    fi
}

summary() {
    printf '\n'
    if ((FAILED == 0)); then
        printf '%s%sAll %d checks passed%s' "$BOLD" "$GREEN" "$PASSED" "$RESET"
        ((WARNED > 0)) && printf ' %s(%d warning%s)%s' "$YELLOW" "$WARNED" "$([[ $WARNED -gt 1 ]] && echo s)" "$RESET"
        printf '. On to the next stage!\n'
        exit 0
    else
        printf '%s%s%d of %d checks failed.%s Fix them and run me again.\n' \
            "$BOLD" "$RED" "$FAILED" "$((PASSED + FAILED))" "$RESET"
        exit 1
    fi
}

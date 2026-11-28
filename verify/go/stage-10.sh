# Stage 10 — Publishing on the module proxy

check_go_module
mod="$(module_path)"

section "Ready for the proxy"
if in_ci; then
    skip "module path matches the GitHub repository"
else
    url="$(git remote get-url origin 2>/dev/null)"
    repo="$(sed -E 's#^(https://|git@)##; s#:#/#; s#\.git$##' <<<"$url")"
    if [[ -n "$repo" && "$mod" == "$repo" ]]; then pass "module path matches the repository ($repo)"
    else fail "module path '$mod' does not match the repository '${repo:-?}'" "nobody can go get it otherwise: go mod edit -module $repo"; fi
fi
if compgen -G "LICENSE*" >/dev/null; then pass "a LICENSE file at the root (pkg.go.dev only shows docs for licensed modules)"
else fail "no LICENSE file at the root"; fi
check_run "go mod tidy has nothing to change" "run: go mod tidy" go mod tidy -diff

section "Version stamping"
if grep -qs 'debug.ReadBuildInfo' cmd/slug/*.go; then pass "the CLI reads its module version from the build info"
else fail "the CLI does not use debug.ReadBuildInfo" "go install ...@v0.1.0 binaries should report v0.1.0 (task 10.2)"; fi
build_cli
if [[ -x "$SLUG_BIN" ]]; then
    stamped="$SHIPWRIGHT_TMP/slug-stamped"
    if go build -ldflags "-X main.version=v9.9.9" -o "$stamped" ./cmd/slug 2>/dev/null &&
        "$stamped" --version 2>/dev/null | grep -q 'v9\.9\.9'; then
        pass "-ldflags \"-X main.version=...\" sets the version"
    else
        fail "-ldflags \"-X main.version=...\" does not change --version" "keep a package-level var version string in main"
    fi
fi

section "Pre-release"
if in_ci; then
    skip "pre-release tag"
else
    rc="$(git tag --list 'v*-*' --sort=-v:refname | head -n 1)"
    if [[ -z "$rc" ]]; then
        fail "no pre-release tag (like v0.1.0-rc.1)" "git tag -a v0.1.0-rc.1 -m v0.1.0-rc.1 && git push origin v0.1.0-rc.1"
    else
        check_annotated_tag "$rc"
        if GOPROXY=https://proxy.golang.org GOFLAGS=-mod=mod go list -m "$mod@$rc" >/dev/null 2>&1; then
            pass "proxy.golang.org serves $mod@$rc"
        else
            warn "proxy.golang.org does not serve $mod@$rc yet" "GOPROXY=https://proxy.golang.org go list -m $mod@$rc"
        fi
    fi
fi
warn_uncommitted

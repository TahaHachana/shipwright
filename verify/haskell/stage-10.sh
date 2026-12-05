# Stage 10 — Packaging & publishing

check_cabal_package
pkg="$(package_name)"
cabal="$(cabal_file)"

section "Name"
if [[ "$pkg" != slug ]]; then pass "the package has a unique name ($pkg)"
else fail "the name 'slug' is already taken on Hackage" "rename the package, e.g. yourhandle-slug (task 10.1)"; fi
if [[ "$cabal" == "$pkg.cabal" ]]; then pass "the .cabal file is named after the package"
else fail "$cabal should be named $pkg.cabal" "git mv $cabal $pkg.cabal"; fi
if [[ -f src/Text/Slug.hs ]]; then pass "the module is still Text.Slug"
else warn "src/Text/Slug.hs is gone" "renaming the package doesn't require renaming modules"; fi

section "Metadata"
for field in synopsis description category maintainer homepage bug-reports; do
    check_grep "$cabal" "^$field:" "$field" "Hackage shows it on the package page (task 10.2)"
done
check_grep "$cabal" '^source-repository +head' "a source-repository head stanza"
check_grep README.md "build-depends.*$pkg|$pkg.*build-depends" "README uses the new package name in build-depends" "Add \`$pkg ^>=0.1\` to the build-depends ... (task 10.2)"
check_run "cabal check" "fix the problems above" cabal check

section "Source distribution"
rm -f dist-newstyle/sdist/"$pkg"-*.tar.gz
check_run "cabal sdist" "fix the errors above" cabal sdist
tarball="$(compgen -G "dist-newstyle/sdist/$pkg-*.tar.gz" | head -n 1)"
if [[ -n "$tarball" ]] && tar -tzf "$tarball" | grep -q '/test/data/vectors.json$'; then
    pass "the source package contains test/data/vectors.json"
else
    fail "the source package lacks test/data/vectors.json, so its tests fail" "list it in extra-source-files (task 10.3)"
fi

section "Documentation for Hackage"
rm -f dist-newstyle/"$pkg"-*-docs.tar.gz
check_run "cabal haddock --haddock-for-hackage" "fix the Haddock errors above" \
    cabal haddock "lib:$pkg" --haddock-for-hackage
if compgen -G "dist-newstyle/$pkg-*-docs.tar.gz" >/dev/null; then pass "the documentation tarball exists"
else fail "no documentation tarball in dist-newstyle/" "cabal haddock lib:$pkg --haddock-for-hackage (task 10.4)"; fi
warn_uncommitted

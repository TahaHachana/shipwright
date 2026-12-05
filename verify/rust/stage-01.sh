# Stage 1 — Development environment

section "Pinned toolchain"
check_file rust-toolchain.toml "create it — see task 1.2"
check_grep rust-toolchain.toml '^\[toolchain\]' "rust-toolchain.toml has a [toolchain] table"
check_grep rust-toolchain.toml '^channel *= *"[^"]+"' "a channel is pinned" 'e.g. channel = "1.99"'
check_grep rust-toolchain.toml 'components *=.*rustfmt' "rustfmt component listed"
check_grep rust-toolchain.toml 'components *=.*clippy' "clippy component listed"
check_run "cargo works with the pinned toolchain" "is rustup installed? run: rustup show" cargo --version
if rustup show active-toolchain 2>/dev/null | grep -q 'rust-toolchain.toml'; then
    pass "rustup picks the toolchain from rust-toolchain.toml"
else
    fail "rustup is not using rust-toolchain.toml" "run: rustup show active-toolchain"
fi

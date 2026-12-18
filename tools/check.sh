#!/usr/bin/env bash
# The SDK ladder for this port, inside one build-slot lease:
#
#   BUILD_LOCAL=1 ports/tools/build-slot.sh run --job mss-check --port ports/mss \
#       --step build -- ports/mss/tools/check.sh
#
# BUILD_LOCAL=1 is scoped to this ladder's package steps: the shared
# `cargo-horizon-mod` binary needs GLIBC_2.44, which the remote runner box
# does not have (measured: the remote run fails to exec it). The unit/clippy
# steps would run remotely, but one lease must hold the whole ladder for the
# package bytes to be the ones just tested.
#
# It proves the crate compiles and tests against the pinned SDK, that the
# package is well formed and fits the build it declares, that two builds are
# byte-identical, and that the carried content still verifies against the jar.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1

export PATH="/home/adlf/Desktop/all_the_mods_10_rust_rewrite/ports/_shared/bin/horizon-7ec3f5b:$PATH"
export HORIZON_SDK_BASE="${HORIZON_SDK_BASE:-/home/adlf/Desktop/all_the_mods_10_rust_rewrite/ports/_shared/sdk/7ec3f5b/channel}"
export TMPDIR="${TMPDIR:-$PWD/target/tmp}"
mkdir -p "$TMPDIR"

status=0
step() {
    echo "== $*"
    "$@" || status=1
}

step env CARGO_INCREMENTAL=0 cargo test --offline
step env CARGO_INCREMENTAL=0 cargo clippy --offline --all-targets -- -D warnings
step env CARGO_INCREMENTAL=0 cargo fmt --check
step python3 tools/apply_patches.py --check
step python3 tools/verify_content.py --content .

# `cargo test` writes a root Cargo.lock, and the packer would ship it: the package carries the
# crate's sources and content, never the lock (the launcher resolves against its own SDK).
rm -f Cargo.lock
step env CARGO_INCREMENTAL=0 cargo horizon-mod build
cp target/horizon-mod/mss.hmod ./mss.hmod || status=1
step python3 tools/notice.py mss.hmod

# The deliverable is the port root's copy: `check` and `fits` must see the bytes this run built.
step cargo horizon-mod check mss.hmod
step cargo horizon-mod fits --build 7ec3f5b mss.hmod

# A second build in the same lease, compared byte-for-byte with the delivered copy.
rm -f Cargo.lock
step env CARGO_INCREMENTAL=0 cargo horizon-mod build
step python3 tools/notice.py target/horizon-mod/mss.hmod
cmp target/horizon-mod/mss.hmod ./mss.hmod || status=1

echo "== package"
stat -c '%s bytes  %n' mss.hmod || status=1
sha256sum mss.hmod || status=1
python3 -c 'import sys,zipfile; print(f"{len(zipfile.ZipFile(sys.argv[1]).namelist())} entries")' mss.hmod || status=1
echo "CHECK_EXIT:$status"
exit $status

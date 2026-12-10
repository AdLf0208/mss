#!/usr/bin/env bash
# Reproduce the carried content from the ATM10 1.21.1 jar, at the campaign pin.
#
# 1. verify the jar by its SHA-1 (licence-cache copy, the pack's jar);
# 2. `horizon-port-pack carry` with the pin-built tool into a scratch work tree;
# 3. copy the carried folder into `content/` (carry evidence) and the package
#    root (`assets/`, `data/`), then apply the chain-rename patch and verify.
#
# The carry tool is built from the pin once and kept in the port's target:
#   ports/tools/build-slot.sh run --job mss-portpack --port ports/mss --step build -- \
#       bash -c 'cd <pin checkout> && cargo build --locked --offline -p horizon-port-pack'
# (that build ran scoped-local: BUILD_LOCAL=1 ports/tools/build-slot.sh …, because
# the remote runner's slot target dir does not surface the pin's binary and the
# shared cargo-horizon-mod needs a newer glibc than the remote box has).
# Point CARRY at the binary (default: ports/mss/target/bin/horizon-port-pack).
#
#   bash tools/carry.sh
set -euo pipefail

PORT=$(cd "$(dirname "$0")/.." && pwd)
CAMPAIGN=$(cd "$PORT/../.." && pwd)
JAR_NAME=MoogsSoaringStructures-universal-1.21-2.2.0.jar
JAR_SHA1=1284c673b46a50b0557c2c018f677323484665f6
JAR=$CAMPAIGN/ports/_shared/licence-cache/$JAR_NAME
CARRY=${CARRY:-$PORT/target/bin/horizon-port-pack}
RES=${RES:-${HORIZON_RES:-/home/adlf/Desktop/horizon/.local/horizon-client/26.3}}
WORK=${WORK:-/tmp/opencode/mss-carry}

[ -x "$CARRY" ] || { echo "missing horizon-port-pack: $CARRY" >&2; exit 1; }
[ -f "$JAR" ] || { echo "missing jar: $JAR" >&2; exit 1; }
got=$(sha1sum "$JAR" | cut -d' ' -f1)
[ "$got" = "$JAR_SHA1" ] || { echo "jar sha1 $got, expected $JAR_SHA1" >&2; exit 1; }
echo "jar $JAR_NAME sha1=$got"

rm -rf "$WORK"
mkdir -p "$WORK/jars" "$WORK/mods"
cp "$JAR" "$WORK/jars/$JAR_NAME"
cp "$PORT/patches/inventory.json" "$WORK/inventory.json"
# The tool resolves the inventory's jar path relative to its cwd.
(cd "$WORK" && "$CARRY" carry "$WORK" --resources "$RES" mss)

rm -rf "$PORT/content/data" "$PORT/content/assets"
mkdir -p "$PORT/content"
cp -a "$WORK/mods/mss/carry/." "$PORT/content/"
cp "$WORK/mods/mss/carry-report.json" "$PORT/content/carry-report.json"
# The carry's own manifest inside content/ makes the SDK packer refuse the
# root package ("unexpected package path: content/horizon-mod.toml"); the
# root manifest is this port's, so the evidence copy drops it (bettermineshafts
# keeps the same shape).
rm -f "$PORT/content/horizon-mod.toml"
# The SDK package reads `assets/` and `data/` at its root; the carried copy stays in `content/`.
rm -rf "$PORT/assets" "$PORT/data"
mkdir -p "$PORT/assets" "$PORT/data"
cp -a "$PORT/content/assets/." "$PORT/assets/"
cp -a "$PORT/content/data/." "$PORT/data/"
python3 "$PORT/tools/apply_patches.py"
python3 "$PORT/tools/verify_content.py" --content "$PORT" --resources "$RES"
echo "carry reproduced; build with tools/check.sh"

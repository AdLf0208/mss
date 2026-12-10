#!/usr/bin/env bash
# Fail-capable in-game leg for the MSS first slice: three carried structure
# families placed through `/place structure`, counted from the requested
# anchor (player teleported to the anchor, `ctl find-block <sig> 48` before
# and after). Seed 20261105; every signature is 0 in its box before the place
# (asserted), so the after-count can only be the placed template's.
#
# Method notes (measured in probes, see evidence/mss/probe*.log):
# - a `fill` clear of the whole box is refused by the pin
#   ("Too many blocks ... maximum 32768"), so sites are proven empty by the
#   before-counts instead of cleared;
# - requested y=100 reproduces the sampled-anchor placement for the small
#   families (the reply repeats the requested position); counts are taken at
#   that anchor after a settle wait.
#
# Legs (all in the modded run):
#  A. `mss:tree_1` (uniform absolute start_height 35..100, size 2):
#     `minecraft:moss_block` 0 -> >= 10. Threshold derived from the start
#     template `1_21_0/tree_1`: 44 moss_block blocks in its palette (3718
#     blocks total, 13x22x13); the observed count is exactly 44.
#  B. `mss:mushroom` (size 1): `minecraft:mycelium` 0 -> >= 100 and
#     `minecraft:red_mushroom_block` 0 -> >= 50. Start template
#     `1_21_4/mushroom` (35x27x30) carries 323 mycelium and 175
#     red_mushroom_block; observed 323 and 144 (the 48-radius box clips the
#     template's far corner).
#  C. `mss:desert_well` (size 1): `minecraft:mangrove_roots` 0 -> >= 50.
#     Start template `1_21_5/desert_well` (26x44x26) carries 204
#     mangrove_roots; observed 111 inside the 48-radius box.
#  D. `mss:not_a_structure` is refused by name.
#
# `mss:arena` is deliberately not a leg: `/place structure mss:arena` answers
# "Failed to place structure" at every site/height probed (evidence/mss/
# probe3.log, probe4.log, probe5.log), so the arena family is recorded
# blocked(piece_limited-assemble-returns-none) in notes.md, not claimed.
#
# Control leg (`GAME=$CONTROL_GAME`, the same Nightly without the package):
# the tree place is refused (`There is no structure with type
# "mss:tree_1"`) and leg A fails -> FAIL + EXIT:1.
# SELFTEST=structure inverts leg A (asserts the moss is absent after a
# successful place) -> FAIL + EXIT:1.
#
# Headless parsed counts only: no screenshot oracle is claimed.
set -Eeuo pipefail
trap 'echo "FAILED at line $LINENO: $BASH_COMMAND" >&2' ERR

CLONE=${CLONE:-/home/adlf/Desktop/all_the_mods_10_rust_rewrite}
PORT=$CLONE/ports/mss
EVIDENCE=${EVIDENCE:-$CLONE/ports/_shared/evidence/mss}
CTL=${CTL:-/home/adlf/.cache/horizon-e2e/11cd443/mss/horizon-ctl}
GAME=${GAME:-/home/adlf/.cache/horizon-e2e/11cd443/mss/horizon-client}
CONTROL_GAME=${CONTROL_GAME:-/home/adlf/.cache/horizon-e2e/11cd443/control/horizon-client}
RES=${RES:-${HORIZON_RES:-/home/adlf/.cache/horizon-e2e/root/data/horizon-launcher/versions/nightly-2026-12-06-11cd443/.local/horizon-client/26.3}}
SELFTEST=${SELFTEST:-0}
LEG=${LEG:-e2e}
if [ "$GAME" = "$CONTROL_GAME" ]; then LEG=e2e-control; fi
if [ "$SELFTEST" = structure ]; then LEG=e2e-selftest; fi
SOCK=${SOCK:-${E2E_TMP:-$HOME/.cache/horizon-e2e/scratch}/mss-$LEG.sock}

for f in "$CTL" "$GAME"; do
    [ -x "$f" ] || { echo "missing binary: $f" >&2; exit 1; }
done
[ -d "$RES/assets" ] || { echo "missing prepared resources: $RES" >&2; exit 1; }

mkdir -p "$EVIDENCE" "$(dirname "$SOCK")"
LOG=${LOG:-$EVIDENCE/$LEG.log}
exec > >(tee "$LOG") 2>&1

SCRATCH=$(mktemp -d "${E2E_TMP:-$HOME/.cache/horizon-e2e/scratch}"/mss-$LEG.XXXXXX)
export HORIZON_HOME=$SCRATCH/home
export HORIZON_LAUNCHER_HOME=$SCRATCH/launcher
export XDG_DATA_HOME=$SCRATCH/data
export XDG_CONFIG_HOME=$SCRATCH/config
export HORIZON_NO_AUDIO=1
mkdir -p "$HORIZON_HOME" "$XDG_DATA_HOME" "$XDG_CONFIG_HOME"
cd "$SCRATCH"
rm -f "$SOCK"

ctl() { "$CTL" --socket "$SOCK" "$@"; }
fail() { echo "FAIL: $*" >&2; exit 1; }
say() { echo "== $* =="; }
count() { ctl find-block "$1" 48 | jq -r '.count'; }

finish() {
    local status=$?
    ctl quit >/dev/null 2>&1 || true
    sleep 1
    rm -rf "$SCRATCH" || true
    echo "E2E EXIT:$status"
}
trap finish EXIT

say "leg $LEG: $GAME"
rm -f "$SOCK"
ctl launch --game "$GAME" --headless --resources "$RES" --no-pause >/dev/null
[ -S "$SOCK" ] || fail "the game did not start: no socket at $SOCK"
echo "release: $(ctl hello | jq -r '.release')"

ctl open MssWorld 20261105 creative >/dev/null
ctl wait-ready 400 >/dev/null
ctl command "gamerule spawn_mobs false" >/dev/null

site() { # x z: force-load a box around the anchor and stand at it
    ctl command "forceload remove all" >/dev/null
    local fl
    fl=$(ctl command "forceload add $(($1 - 24)) $(($2 - 24)) $(($1 + 24)) $(($2 + 24))" | jq -r '.chat | join("\n")')
    echo "$fl"
    echo "$fl" | grep -q 'force loaded' || fail "the site at $1 $2 was not force-loaded"
    ctl tp "$1" 100 "$2" >/dev/null
    ctl wait 40 >/dev/null
}

place() { # id x z: place at the requested anchor and settle
    REPLY=$(ctl command "place structure mss:$1 $2 100 $3" | jq -r '.chat | join("\n")')
    echo "place $1 reply: $REPLY"
    ctl wait 60 >/dev/null
    ctl tp "$2" 100 "$3" >/dev/null
    ctl wait 20 >/dev/null
}

# ---------------------------------------------------------------- leg A: tree_1
say "A. tree_1: count moss_block at the anchor before and after the place"
site 0 0
BEFORE_MOSS=$(count moss_block)
echo "before: moss_block=$BEFORE_MOSS"
[ "$BEFORE_MOSS" = 0 ] || fail "moss_block was already in the tree_1 box before the place"
place tree_1 0 0
echo "$REPLY" | grep -q 'Generated structure "mss:tree_1" at 0, 100, 0' \
    || fail "the engine did not place mss:tree_1 at the anchor: $REPLY"
MOSS=$(count moss_block)
echo "after: moss_block=$MOSS (start template 1_21_0/tree_1 carries 44)"
if [ "$SELFTEST" = structure ]; then
    [ "$MOSS" = 0 ] || fail "SELFTEST: the tree is in the box, so the assertion is alive (moss_block=$MOSS)"
else
    [ "$MOSS" -ge 10 ] || fail "mss:tree_1 placed at 0 100 0 but only $MOSS moss_block blocks are in range (threshold >= 10 of the template's 44)"
fi

# ---------------------------------------------------------------- leg B: mushroom
say "B. mushroom: mycelium and red_mushroom_block at the anchor"
site 0 500
BEFORE_MYC=$(count mycelium)
BEFORE_RED=$(count red_mushroom_block)
echo "before: mycelium=$BEFORE_MYC red_mushroom_block=$BEFORE_RED"
[ "$BEFORE_MYC" = 0 ] && [ "$BEFORE_RED" = 0 ] \
    || fail "a mushroom signature was already in the box before the place"
place mushroom 0 500
echo "$REPLY" | grep -q 'Generated structure "mss:mushroom" at 0, 100, 500' \
    || fail "the engine did not place mss:mushroom at the anchor: $REPLY"
MYC=$(count mycelium)
RED=$(count red_mushroom_block)
echo "after: mycelium=$MYC red_mushroom_block=$RED (start template 1_21_4/mushroom carries 323 and 175)"
[ "$MYC" -ge 100 ] || fail "mss:mushroom placed but only $MYC mycelium blocks are in range (threshold >= 100 of the template's 323)"
[ "$RED" -ge 50 ] || fail "mss:mushroom placed but only $RED red_mushroom_block blocks are in range (threshold >= 50 of the template's 175)"

# ---------------------------------------------------------------- leg C: desert_well
say "C. desert_well: mangrove_roots at the anchor"
site 0 900
BEFORE_ROOTS=$(count mangrove_roots)
echo "before: mangrove_roots=$BEFORE_ROOTS"
[ "$BEFORE_ROOTS" = 0 ] || fail "mangrove_roots was already in the desert_well box before the place"
place desert_well 0 900
echo "$REPLY" | grep -q 'Generated structure "mss:desert_well" at 0, 100, 900' \
    || fail "the engine did not place mss:desert_well at the anchor: $REPLY"
ROOTS=$(count mangrove_roots)
echo "after: mangrove_roots=$ROOTS (start template 1_21_5/desert_well carries 204)"
[ "$ROOTS" -ge 50 ] || fail "mss:desert_well placed but only $ROOTS mangrove_roots blocks are in range (threshold >= 50 of the template's 204)"

# ---------------------------------------------------------------- leg D: refusal
say "D. an unknown id is refused by name"
REFUSED=$(ctl command "place structure mss:not_a_structure 0 100 0" | jq -r '.chat | join("\n")')
echo "place reply: $REFUSED"
echo "$REFUSED" | grep -q 'There is no structure with type "mss:not_a_structure"' \
    || fail "mss:not_a_structure was not refused by name"

echo "PASS: mss:tree_1 placed at 0 100 0 with $MOSS moss_block (0 before, threshold >= 10 of the template's 44); mss:mushroom placed with $MYC mycelium and $RED red_mushroom_block; mss:desert_well placed with $ROOTS mangrove_roots; unknown id refused"

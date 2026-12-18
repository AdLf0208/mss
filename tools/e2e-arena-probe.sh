#!/usr/bin/env bash
# Re-probe leg for mss:arena (slice mss-legs2): `/place structure mss:arena`
# at three fresh sites with different requested heights. Slice 1 recorded
# blocked(piece_limited-assemble-returns-none) after "Failed to place
# structure" at 300/700/1100 (y 0/40/64/100/150). This probe logs every
# attempt's reply and the signature counts after it; it asserts nothing
# about placement (the family stays blocked unless a place succeeds and
# the counts below show its blocks), so the run itself exits 0 and the
# verdicts live in the attempt lines.
set -uo pipefail
CLONE=${CLONE:-/home/adlf/Desktop/all_the_mods_10_rust_rewrite}
EVIDENCE=${EVIDENCE:-$CLONE/ports/_shared/evidence/mss}
CTL=${CTL:-/home/adlf/.cache/horizon-e2e/11cd443/mss/horizon-ctl}
GAME=${GAME:-/home/adlf/.cache/horizon-e2e/11cd443/mss/horizon-client}
RES=${RES:-/home/adlf/.cache/horizon-e2e/root/data/horizon-launcher/versions/nightly-2026-12-06-11cd443/.local/horizon-client/26.3}
LEG=e2e-arena-probe
SOCK=${SOCK:-${E2E_TMP:-$HOME/.cache/horizon-e2e/scratch}/mss-$LEG.sock}
for f in "$CTL" "$GAME"; do
    [ -x "$f" ] || { echo "missing binary: $f" >&2; exit 1; }
done
mkdir -p "$EVIDENCE" "$(dirname "$SOCK")"
LOG=${LOG:-$EVIDENCE/$LEG.log}
exec > >(tee "$LOG") 2>&1
SCRATCH=$(mktemp -d "${E2E_TMP:-$HOME/.cache/horizon-e2e/scratch}"/mss-$LEG.XXXXXX)
export HORIZON_HOME=$SCRATCH/home HORIZON_LAUNCHER_HOME=$SCRATCH/launcher
export XDG_DATA_HOME=$SCRATCH/data XDG_CONFIG_HOME=$SCRATCH/config HORIZON_NO_AUDIO=1
mkdir -p "$HORIZON_HOME" "$XDG_DATA_HOME" "$XDG_CONFIG_HOME"
cd "$SCRATCH"
rm -f "$SOCK"
ctl() { "$CTL" --socket "$SOCK" "$@"; }
finish() {
    local status=$?
    ctl quit >/dev/null 2>&1 || true
    sleep 1
    rm -rf "$SCRATCH" || true
    echo "E2E EXIT:$status"
}
trap finish EXIT
ctl launch --game "$GAME" --headless --resources "$RES" --no-pause >/dev/null
[ -S "$SOCK" ] || { echo "FAIL: the game did not start" >&2; exit 1; }
ctl open MssArenaProbe 20261105 creative >/dev/null
ctl wait-ready 400 >/dev/null
ctl command "gamerule spawn_mobs false" >/dev/null
try_arena() { # x z y
    local x=$1 z=$2 y=$3
    ctl command "forceload add $((x - 64)) $((z - 64)) $((x + 64)) $((z + 64))" >/dev/null
    ctl tp "$x" 200 "$z" >/dev/null
    ctl wait 40 >/dev/null
    local before
    before=$(ctl find-block white_wool 96 | jq -r '.count')
    local reply
    reply=$(ctl command "place structure mss:arena $x $y $z" | jq -r '.chat | join("\n")')
    echo "arena attempt x=$x y=$y z=$z before_white_wool96=$before reply: $reply"
    ctl wait 80 >/dev/null
    ctl tp "$x" 150 "$z" >/dev/null
    ctl wait 20 >/dev/null
    echo "  after: white_wool96=$(ctl find-block white_wool 96 | jq -r '.count') trial_spawner96=$(ctl find-block trial_spawner 96 | jq -r '.count') vault96=$(ctl find-block vault 96 | jq -r '.count')"
}
try_arena 3000 300 130
try_arena 3400 300 150
try_arena 3800 300 170
echo "arena probe complete: every attempt above is recorded; a Generated reply with signature counts would lift the block, Failed replies keep it"

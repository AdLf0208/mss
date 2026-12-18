#!/usr/bin/env bash
# Diagnostic probe2 for slice mss-legs15: in legs15-probe, cherry_river at
# 0/12400 and frozen_pond at 0/12800 answered "Generated structure" but every
# box64 count (even stone) was 0 before and after, and the centre columns read
# all-air y[32,319]. nether_portal at 0/13200 in the same run placed with exact
# template counts. This probe checks, at the cherry site: the forceload reply,
# player state after tp, single block reads down the column, stone counts at
# half=32 and half=96 before the place, then places and re-reads plus a
# find-block sweep and centre_top at several offsets. Reports only.
set -uo pipefail
CLONE=${CLONE:-/home/adlf/Desktop/all_the_mods_10_rust_rewrite}
EVIDENCE=${EVIDENCE:-$CLONE/ports/_shared/evidence/mss}
CTL=${CTL:-/home/adlf/.cache/horizon-e2e/11cd443/mss/horizon-ctl}
GAME=${GAME:-/home/adlf/.cache/horizon-e2e/11cd443/mss/horizon-client}
RES=${RES:-${HORIZON_RES:-/home/adlf/.cache/horizon-e2e/root/data/horizon-launcher/versions/nightly-2026-12-06-11cd443/.local/horizon-client/26.3}}
LEG=legs15-probe2
SOCK=${SOCK:-${E2E_TMP:-$HOME/.cache/horizon-e2e/scratch}/mss-$LEG.sock}
for f in "$CTL" "$GAME"; do [ -x "$f" ] || { echo "missing binary: $f" >&2; exit 1; }; done
mkdir -p "$EVIDENCE" "$(dirname "$SOCK")"
LOG=${LOG:-$EVIDENCE/$LEG.log}
exec > >(tee "$LOG") 2>&1
SCRATCH=$(mktemp -d "${E2E_TMP:-$HOME/.cache/horizon-e2e/scratch}"/mss-$LEG.XXXXXX)
export HORIZON_HOME=$SCRATCH/home HORIZON_LAUNCHER_HOME=$SCRATCH/launcher
export XDG_DATA_HOME=$SCRATCH/data XDG_CONFIG_HOME=$SCRATCH/config HORIZON_NO_AUDIO=1
mkdir -p "$HORIZON_HOME" "$XDG_DATA_HOME" "$XDG_CONFIG_HOME"
cd "$SCRATCH"; rm -f "$SOCK"
ctl() { "$CTL" --socket "$SOCK" "$@"; }
finish() { local s=$?; ctl quit >/dev/null 2>&1 || true; sleep 1; rm -rf "$SCRATCH" || true; echo "E2E EXIT:$s"; }
trap finish EXIT
ctl launch --game "$GAME" --headless --resources "$RES" --no-pause >/dev/null
[ -S "$SOCK" ] || { echo "FAIL: the game did not start" >&2; exit 1; }
echo "release: $(ctl hello | jq -r '.release')"
ctl open MssWorld 20261105 creative >/dev/null
ctl wait-ready 400 >/dev/null
ctl command "gamerule spawn_mobs false" >/dev/null

wide_scan() { # block ax az half
    local block=$1 ax=$2 az=$3 half=$4 total=0 bx bz y1 c resp
    bx=$((ax - half))
    while [ "$bx" -lt $((ax + half)) ]; do
        bz=$((az - half))
        while [ "$bz" -lt $((az + half)) ]; do
            for y1 in 32 64 96 128 160 192 224 256 288; do
                resp=$(ctl blocks "$bx" "$y1" "$bz" $((bx + 31)) $((y1 + 31)) $((bz + 31)))
                c=$(echo "$resp" | jq -r --arg b "minecraft:$block" '.counts[$b] // 0')
                total=$((total + c))
            done
            bz=$((bz + 32))
        done
        bx=$((bx + 32))
    done
    echo "$total"
}

centre_top() { # x z label
    local x=$1 z=$2 y blk
    for y in $(seq 319 -1 32); do
        blk=$(ctl block "$x" "$y" "$z" | jq -r '.block // ""')
        case "$blk" in
            minecraft:air|minecraft:cave_air|minecraft:void_air|"") ;;
            *) echo "CENTRE_TOP $3 at $x $y $z = $blk"; return 0 ;;
        esac
    done
    echo "CENTRE_TOP $3 at $x ? $z = (all air y[32,319])"
}

diag_site() { # id z
    local id=$1 z=$2
    echo "== diag $id at 0 $z =="
    echo "forceload remove: $(ctl command 'forceload remove all' | jq -r '.chat | join("\n")')"
    echo "forceload add: $(ctl command "forceload add -80 $((z - 80)) 80 $((z + 80))" | jq -r '.chat | join("\n")')"
    echo "tp: $(ctl command "tp @s 0 100 $z" | jq -r '.chat | join("\n")')"
    ctl wait 40 >/dev/null
    echo "state: $(ctl state | jq -c '{position:.player.position, dimension:.player.dimension}')"
    for y in 319 200 150 120 100 90 80 70 64 63 62 50 40 33; do
        echo "block 0 $y $z = $(ctl block 0 "$y" "$z" | jq -r '.block // ""')"
    done
    centre_top 0 "$z" "${id}-before"
    echo "stone half32: $(wide_scan stone 0 "$z" 32)"
    echo "stone half96: $(wide_scan stone 0 "$z" 96)"
    echo "grass_block half32: $(wide_scan grass_block 0 "$z" 32)"
    echo "place: $(ctl command "place structure mss:$id 0 100 $z" | jq -r '.chat | join("\n")')"
    ctl wait 60 >/dev/null
    ctl tp 0 100 "$z" >/dev/null; ctl wait 20 >/dev/null
    echo "state after: $(ctl state | jq -c '{position:.player.position}')"
    centre_top 0 "$z" "${id}-after"
    centre_top -16 "$z" "${id}-after-x-16"
    centre_top 16 "$z" "${id}-after-x16"
    centre_top 0 $((z - 16)) "${id}-after-z-16"
    centre_top 0 $((z + 16)) "${id}-after-z16"
    echo "stone half32 after: $(wide_scan stone 0 "$z" 32)"
    echo "find-block cherry_wood 48: $(ctl find-block cherry_wood 48)"
    echo "find-block snow_block 48: $(ctl find-block snow_block 48)"
    echo "find-block ice 48: $(ctl find-block ice 48)"
    echo "find-block moss_block 48: $(ctl find-block moss_block 48)"
}

diag_site cherry_river 12400
diag_site frozen_pond 12800

echo "probe2 done"

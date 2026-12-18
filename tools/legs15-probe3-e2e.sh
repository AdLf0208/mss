#!/usr/bin/env bash
# Probe3 for slice mss-legs15: legs15-probe raced chunk generation at the far
# cherry (0/12400) / frozen (0/12800) sites (all-air reads); legs15-probe2
# showed terrain present and both structures placing (stone delta == template
# stone count exactly: cherry +1320, frozen +1702), the templates landing high
# (centre tops water y243 / ice y238 after). This probe re-measures the
# candidate signatures at both sites with command tp and longer settle waits,
# box64 counts (y[32,319]) before and after, centre-top before/after.
# nether_portal already measured exactly in legs15-probe (all candidates
# 0 before, exact template counts after at 0/13200).
set -uo pipefail
CLONE=${CLONE:-/home/adlf/Desktop/all_the_mods_10_rust_rewrite}
EVIDENCE=${EVIDENCE:-$CLONE/ports/_shared/evidence/mss}
CTL=${CTL:-/home/adlf/.cache/horizon-e2e/11cd443/mss/horizon-ctl}
GAME=${GAME:-/home/adlf/.cache/horizon-e2e/11cd443/mss/horizon-client}
RES=${RES:-${HORIZON_RES:-/home/adlf/.cache/horizon-e2e/root/data/horizon-launcher/versions/nightly-2026-12-06-11cd443/.local/horizon-client/26.3}}
LEG=legs15-probe3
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
                if [ "$c" != 0 ]; then echo "BOX $block x[$bx,$((bx+31))] y[$y1,$((y1+31))] z[$bz,$((bz+31))] count=$c"; fi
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

probe_site() { # id z tag candidates...
    local id=$1 z=$2 tag=$3; shift 3
    echo "== $id probe3 at 0 $z =="
    echo "forceload remove: $(ctl command 'forceload remove all' | jq -r '.chat | join("\n")')"
    echo "forceload add: $(ctl command "forceload add -80 $((z - 80)) 80 $((z + 80))" | jq -r '.chat | join("\n")')"
    echo "tp: $(ctl command "tp @s 0 100 $z" | jq -r '.chat | join("\n")')"
    ctl wait 200 >/dev/null
    centre_top 0 "$z" "${tag}-before"
    local blk B A
    for blk in "$@"; do
        B=$(wide_scan "$blk" 0 "$z" 32); echo "BEFORE_${tag}_${blk}_BOX64=$B"
    done
    echo "place: $(ctl command "place structure mss:$id 0 100 $z" | jq -r '.chat | join("\n")')"
    ctl wait 60 >/dev/null
    ctl command "tp @s 0 100 $z" >/dev/null; ctl wait 60 >/dev/null
    centre_top 0 "$z" "${tag}-after"
    for blk in "$@"; do
        A=$(wide_scan "$blk" 0 "$z" 32); echo "AFTER_${tag}_${blk}_BOX64=$A"
    done
}

probe_site cherry_river 12400 cherry cherry_wood cherry_log moss_block cobblestone cherry_leaves dead_bubble_coral_block nether_brick_fence stripped_spruce_wood bamboo coarse_dirt stone tuff
probe_site frozen_pond 12800 frozen snow_block ice spruce_wood cyan_terracotta mossy_cobblestone cobblestone_wall pumpkin cobblestone snow light_gray_concrete spruce_fence spruce_leaves stone

echo "probe3 done"

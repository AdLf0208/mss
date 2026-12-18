#!/usr/bin/env bash
# Probe for slice mss-legs10: tree_8 signature choice at 0/8400 (64-box),
# large_tower signature choice at 0/8800 (0-before over y[32,319] in the
# +-96 volume), jungle at leg Q's site 0/6800 + abandoned double-chest
# halves at the legs9-probe sites. Reports only; asserts nothing.
set -uo pipefail
CLONE=${CLONE:-/home/adlf/Desktop/all_the_mods_10_rust_rewrite}
EVIDENCE=${EVIDENCE:-$CLONE/ports/_shared/evidence/mss}
CTL=${CTL:-/home/adlf/.cache/horizon-e2e/11cd443/mss/horizon-ctl}
GAME=${GAME:-/home/adlf/.cache/horizon-e2e/11cd443/mss/horizon-client}
RES=${RES:-${HORIZON_RES:-/home/adlf/.cache/horizon-e2e/root/data/horizon-launcher/versions/nightly-2026-12-06-11cd443/.local/horizon-client/26.3}}
LEG=legs10-probe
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

site() { # x z half
    ctl command "forceload remove all" >/dev/null
    ctl command "forceload add $(($1 - $3)) $(($2 - $3)) $(($1 + $3)) $(($2 + $3))" >/dev/null
    ctl tp "$1" 100 "$2" >/dev/null
    ctl wait 40 >/dev/null
}

interact_chest() { # x y z label
    local CX=$1 CY=$2 CZ=$3 label=$4 SPOT="" SPOT_BLOCK="" d nb below
    echo "-- interact $label chest at $CX $CY $CZ: block=$(ctl block "$CX" "$CY" "$CZ" | jq -r '.block // ""')"
    for d in "1 0" "-1 0" "0 1" "0 -1" "1 1" "1 -1" "-1 1" "-1 -1" "2 0" "-2 0" "0 2" "0 -2"; do
        set -- $d
        nb=$(ctl block $((CX + $1)) "$CY" $((CZ + $2)) | jq -r '.block // ""')
        below=$(ctl block $((CX + $1)) $((CY - 1)) $((CZ + $2)) | jq -r '.block // ""')
        echo "   neighbour $((CX + $1)) $CY $((CZ + $2)) = $nb below=$below"
        case "$nb" in
            minecraft:air|minecraft:moss_carpet|minecraft:short_grass|minecraft:tall_grass|minecraft:snow)
                if [ -z "$SPOT" ]; then SPOT="$((CX + $1)) $((CZ + $2))"; SPOT_BLOCK="$nb"; fi ;;
        esac
    done
    if [ -z "$SPOT" ]; then echo "   NO PASSABLE STAND CELL for $label $CX $CY $CZ"; return 0; fi
    local SX SZ; read -r SX SZ <<<"$SPOT"
    BELOW=$(ctl block "$SX" $((CY - 1)) "$SZ" | jq -r '.block // ""')
    echo "   stand cell $SX $CY $SZ = $SPOT_BLOCK below=$BELOW"
    if [ "$BELOW" = "minecraft:air" ]; then
        echo "   floor: $(ctl command "setblock $SX $((CY - 1)) $SZ minecraft:stone" | jq -r '.chat | join("\n")')"
    fi
    echo "   tp: $(ctl command "tp @s $SX $CY $SZ" | jq -r '.chat | join("\n")')"
    ctl wait 5 >/dev/null
    echo "   player after tp: $(ctl state | jq -c '.player.position')"
    echo "   look-at-block: $(ctl look-at-block "$CX" "$CY" "$CZ")"
    local INTERACT; INTERACT=$(ctl interact "$CX" "$CY" "$CZ"); echo "   interact try1: $INTERACT"
    if ! echo "$INTERACT" | grep -q '"screen":"container"' && [ "$SPOT_BLOCK" != "minecraft:air" ]; then
        echo "   clear stand cell: $(ctl command "setblock $SX $CY $SZ minecraft:air" | jq -r '.chat | join("\n")')"
        echo "   tp: $(ctl command "tp @s $SX $CY $SZ" | jq -r '.chat | join("\n")')"
        ctl wait 5 >/dev/null
        echo "   look-at-block: $(ctl look-at-block "$CX" "$CY" "$CZ")"
        INTERACT=$(ctl interact "$CX" "$CY" "$CZ"); echo "   interact try2(cleared): $INTERACT"
    fi
    ctl wait 10 >/dev/null
    local CONTAINER; CONTAINER=$(ctl container "$CX" "$CY" "$CZ")
    echo "   container raw: $CONTAINER"
    echo "   stacks: $(echo "$CONTAINER" | jq '[.slots[] | select(. != null)] | length')"
    echo "   ids: $(echo "$CONTAINER" | jq -r '[.slots[] | select(. != null) | .item] | unique | join(" ")')"
    echo "   detail: $(echo "$CONTAINER" | jq -c '[.slots[] | select(. != null)]')"
    ctl close >/dev/null 2>&1 || true
}

# ---- tree_8 at fresh site 0 8400 (64-box volume x[-32,31] z[8368,8431])
echo "== tree_8 probe at 0 8400 =="
site 0 8400 80
for blk in oak_wood moss_block spruce_fence spruce_slab cobblestone_slab coarse_dirt podzol cobblestone; do
    echo "before $blk box64:"
    B=$(wide_scan "$blk" 0 8400 32); echo "BEFORE_TREE8_${blk}_BOX64=$B"
done
echo "place: $(ctl command 'place structure mss:tree_8 0 100 8400' | jq -r '.chat | join("\n")')"
ctl wait 60 >/dev/null
ctl tp 0 100 8400 >/dev/null; ctl wait 20 >/dev/null
for blk in oak_wood moss_block spruce_fence spruce_slab cobblestone_slab coarse_dirt podzol cobblestone oak_leaves; do
    echo "after $blk box64:"
    A=$(wide_scan "$blk" 0 8400 32); echo "AFTER_TREE8_${blk}_BOX64=$A"
done

# ---- large_tower at fresh site 0 8800 (wide96 volume)
echo "== large_tower probe at 0 8800 =="
ctl command "forceload remove all" >/dev/null
ctl command "forceload add -128 8672 128 8928" >/dev/null
ctl tp 0 100 8800 >/dev/null; ctl wait 40 >/dev/null
for blk in stripped_oak_wood stripped_spruce_wood spruce_trapdoor bookshelf stone_bricks; do
    echo "before $blk wide96:"
    B=$(wide_scan "$blk" 0 8800 96); echo "BEFORE_LARGE_TOWER_${blk}_WIDE96=$B"
done
echo "place: $(ctl command 'place structure mss:large_tower 0 100 8800' | jq -r '.chat | join("\n")')"
ctl wait 80 >/dev/null
ctl tp 0 100 8800 >/dev/null; ctl wait 20 >/dev/null
for blk in stripped_oak_wood stripped_spruce_wood spruce_trapdoor bookshelf stone_bricks oak_planks; do
    echo "after $blk wide96:"
    A=$(wide_scan "$blk" 0 8800 96); echo "AFTER_LARGE_TOWER_${blk}_WIDE96=$A"
done

# ---- jungle at leg Q site 0 6800 + abandoned double chest halves
echo "== jungle abandoned probe at 0 6800 =="
ctl command "forceload remove all" >/dev/null
ctl command "forceload add -128 6672 128 6928" >/dev/null
ctl tp 0 100 6800 >/dev/null; ctl wait 40 >/dev/null
echo "before stone_bricks wide96:"
B=$(wide_scan stone_bricks 0 6800 96); echo "BEFORE_JUNGLE_stone_bricks_WIDE96=$B"
echo "place: $(ctl command 'place structure mss:jungle 0 100 6800' | jq -r '.chat | join("\n")')"
ctl wait 80 >/dev/null
ctl tp 0 100 6800 >/dev/null; ctl wait 20 >/dev/null
echo "after stone_bricks wide96:"
A=$(wide_scan stone_bricks 0 6800 96); echo "AFTER_JUNGLE_stone_bricks_WIDE96=$A"
# legs9 probe sites: abandoned halves at -22/212/6807 and -22/212/6808,
# air stand cells at -21/212/6807 and -21/212/6808.
for pair in "-22 212 6807" "-22 212 6808"; do
    set -- $pair
    interact_chest "$1" "$2" "$3" "jungle6800-abandoned"
done

echo "probe done"

#!/usr/bin/env bash
# Probe for slice mss-legs13: castle_tower signature choice at 0/10800 (64-box),
# small_tower signature choice at 0/11200 (64-box), plus all chests in both
# towers (sites, stand cells, rolls). Castle start template 1_21_9/castle_tower
# 29x48x31 carries houses_uncommon chests at [17,25,12]/[12,32,12]/[12,33,11]
# and one up-jigsaw into castle_tower_top (whose chest is mss:castle_tower_top);
# small_tower (single piece 33x48x38) carries rare at [24,12,30] and
# houses_rare at [26,37,17]. Centre-column-top read before each place.
# Reports only; asserts nothing.
set -uo pipefail
CLONE=${CLONE:-/home/adlf/Desktop/all_the_mods_10_rust_rewrite}
EVIDENCE=${EVIDENCE:-$CLONE/ports/_shared/evidence/mss}
CTL=${CTL:-/home/adlf/.cache/horizon-e2e/11cd443/mss/horizon-ctl}
GAME=${GAME:-/home/adlf/.cache/horizon-e2e/11cd443/mss/horizon-client}
RES=${RES:-${HORIZON_RES:-/home/adlf/.cache/horizon-e2e/root/data/horizon-launcher/versions/nightly-2026-12-06-11cd443/.local/horizon-client/26.3}}
LEG=legs13-probe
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

centre_top() { # x z label: highest non-air block in the centre column, y[32,319] scan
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

scan_chests() { # ax az half
    local ax=$1 az=$2 half=$3 bx bz y1 resp found
    bx=$((ax - half))
    while [ "$bx" -lt $((ax + half)) ]; do
        bz=$((az - half))
        while [ "$bz" -lt $((az + half)) ]; do
            for y1 in 32 64 96 128 160 192 224 256 288; do
                resp=$(ctl blocks "$bx" "$y1" "$bz" $((bx + 31)) $((y1 + 31)) $((bz + 31)))
                found=$(echo "$resp" | jq -r '.blocks[]? | select(.[3] | startswith("minecraft:chest")) | "\(.[0]) \(.[1]) \(.[2]) \(.[3])"' | tr '\n' ';')
                [ -n "$found" ] && echo "$found"
            done
            bz=$((bz + 32))
        done
        bx=$((bx + 32))
    done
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

# ---- castle_tower at fresh site 0 10800 (64-box volume x[-32,31] z[10768,10831])
echo "== castle_tower probe at 0 10800 =="
site 0 10800 80
centre_top 0 10800 castle10800-before
for blk in stripped_dark_oak_wood moss_block stone_brick_stairs smooth_stone_slab mossy_stone_bricks stone_bricks mossy_cobblestone cracked_stone_bricks nether_brick_fence polished_blackstone_button dark_oak_fence moss_carpet vine cobblestone andesite tuff; do
    echo "before $blk box64:"
    B=$(wide_scan "$blk" 0 10800 32); echo "BEFORE_CASTLE_${blk}_BOX64=$B"
done
echo "place: $(ctl command 'place structure mss:castle_tower 0 100 10800' | jq -r '.chat | join("\n")')"
ctl wait 60 >/dev/null
ctl tp 0 100 10800 >/dev/null; ctl wait 20 >/dev/null
centre_top 0 10800 castle10800-after
for blk in stripped_dark_oak_wood moss_block stone_brick_stairs smooth_stone_slab mossy_stone_bricks stone_bricks mossy_cobblestone cracked_stone_bricks nether_brick_fence polished_blackstone_button dark_oak_fence moss_carpet vine cobblestone andesite tuff; do
    echo "after $blk box64:"
    A=$(wide_scan "$blk" 0 10800 32); echo "AFTER_CASTLE_${blk}_BOX64=$A"
done
echo "castle_tower chests box64:"
CCH=$(scan_chests 0 10800 32 | tr ';' '\n' | sort -t' ' -k2,2n -k1,1n -k3,3n)
echo "$CCH"
echo "chest count: $(echo "$CCH" | grep -c . )"
while read -r CX CY CZ rest; do
    [ -n "${CX:-}" ] || continue
    interact_chest "$CX" "$CY" "$CZ" "castle10800 $rest"
done <<<"$CCH"

# ---- small_tower at fresh site 0 11200 (64-box volume x[-32,31] z[11168,11231])
echo "== small_tower probe at 0 11200 =="
site 0 11200 80
centre_top 0 11200 smalltower11200-before
for blk in oak_wood mossy_cobblestone moss_block stone_bricks oak_log oak_leaves mossy_cobblestone_stairs vine andesite stone lime_terracotta decorated_pot spruce_slab cobblestone_slab; do
    echo "before $blk box64:"
    B=$(wide_scan "$blk" 0 11200 32); echo "BEFORE_SMALL_${blk}_BOX64=$B"
done
echo "place: $(ctl command 'place structure mss:small_tower 0 100 11200' | jq -r '.chat | join("\n")')"
ctl wait 60 >/dev/null
ctl tp 0 100 11200 >/dev/null; ctl wait 20 >/dev/null
centre_top 0 11200 smalltower11200-after
for blk in oak_wood mossy_cobblestone moss_block stone_bricks oak_log oak_leaves mossy_cobblestone_stairs vine andesite stone lime_terracotta decorated_pot spruce_slab cobblestone_slab; do
    echo "after $blk box64:"
    A=$(wide_scan "$blk" 0 11200 32); echo "AFTER_SMALL_${blk}_BOX64=$A"
done
echo "small_tower chests box64:"
SCH=$(scan_chests 0 11200 32 | tr ';' '\n' | sort -t' ' -k2,2n -k1,1n -k3,3n)
echo "$SCH"
echo "chest count: $(echo "$SCH" | grep -c . )"
while read -r CX CY CZ rest; do
    [ -n "${CX:-}" ] || continue
    interact_chest "$CX" "$CY" "$CZ" "smalltower11200 $rest"
done <<<"$SCH"

echo "probe done"

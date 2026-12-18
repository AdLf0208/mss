#!/usr/bin/env bash
# Probe for slice mss-legs16: leaf_hollow signature at 0/13600 (+-96 volume
# y[32,319]) + container mapping, spruce_huts at 0/14000 (64-box) + barrels.
# Derivations before playing (tools/nbt.py palette counts over packaged
# templates; 26.3 pool = 1_21_5 file):
#  - leaf_hollow start 48x30x48, 3 jigsaw blocks (mob_receiver->pillager pool,
#    3_side_pool, 1_side_pool). Palette: oak_wood 30, moss_block 503, mud 653,
#    tuff 1114, stone 8136, stripped_spruce_wood 18, oak_leaves 241.
#    Side pieces: leaf_hollow_side (1_21_0, 41x27x36) oak_wood 29 moss 108;
#    _side_2 (1_21_5, 25x28x48) oak_wood 64 moss 60, 2 crystal chests
#    [3,13,39]+[0,15,42], 3 general barrels; _side_3 (1_21_0, 21x21x23) oak_wood 0.
#    Start containers: crystal chest [37,13,6], houses_uncommon chest
#    [38,12,42] (both single), general barrels [44,17,1][44,17,2][46,17,4]
#    [47,17,4], empty barrel [45,17,4].
#    Structure JSON size=2 (not 5 as slice15 notes guessed) - artefact wins.
#  - spruce_huts start 32x38x31, single piece (0 jigsaw). Palette:
#    snow_block 1556, spruce_stairs 154, cobblestone 371, spruce_wood 30,
#    oak_planks 60, dark_oak_stairs 65, packed_ice 19, blue_ice 18.
#    Containers: 4 general barrels [18,18,17][18,18,18][27,18,9][18,19,17].
# Centre-column-top + far_site y50 readiness poll before each place.
set -uo pipefail
CLONE=${CLONE:-/home/adlf/Desktop/all_the_mods_10_rust_rewrite}
EVIDENCE=${EVIDENCE:-$CLONE/ports/_shared/evidence/mss}
CTL=${CTL:-/home/adlf/.cache/horizon-e2e/11cd443/mss/horizon-ctl}
GAME=${GAME:-/home/adlf/.cache/horizon-e2e/11cd443/mss/horizon-client}
RES=${RES:-${HORIZON_RES:-/home/adlf/.cache/horizon-e2e/root/data/horizon-launcher/versions/nightly-2026-12-06-11cd443/.local/horizon-client/26.3}}
LEG=legs16-probe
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

far_site() { # x z half: forceload, command tp, settle, poll y50 non-air
    ctl command "forceload remove all" >/dev/null
    echo "forceload: $(ctl command "forceload add $(($1 - $3)) $(($2 - $3)) $(($1 + $3)) $(($2 + $3))" | jq -r '.chat | join("\n")')"
    echo "tp: $(ctl command "tp @s $1 100 $2" | jq -r '.chat | join("\n")')"
    ctl wait 200 >/dev/null
    local i blk=minecraft:air
    for i in $(seq 1 60); do
        blk=$(ctl block "$1" 50 "$2" | jq -r '.block // ""')
        if [ "$blk" != "minecraft:air" ] && [ -n "$blk" ]; then break; fi
        ctl wait 20 >/dev/null
    done
    echo "far_site $1 $2 readiness: block at $1 50 $2 = $blk after $i poll(s)"
}

centre_top() {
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

scan_containers() { # ax az half
    local ax=$1 az=$2 half=$3 bx bz y1 resp found
    bx=$((ax - half))
    while [ "$bx" -lt $((ax + half)) ]; do
        bz=$((az - half))
        while [ "$bz" -lt $((az + half)) ]; do
            for y1 in 32 64 96 128 160 192 224 256 288; do
                resp=$(ctl blocks "$bx" "$y1" "$bz" $((bx + 31)) $((y1 + 31)) $((bz + 31)))
                found=$(echo "$resp" | jq -r '.blocks[]? | select(.[3] | startswith("minecraft:chest") or startswith("minecraft:barrel")) | "\(.[0]) \(.[1]) \(.[2]) \(.[3])"' | tr '\n' ';')
                [ -n "$found" ] && echo "$found"
            done
            bz=$((bz + 32))
        done
        bx=$((bx + 32))
    done
}

interact_chest() { # x y z label
    local CX=$1 CY=$2 CZ=$3 label=$4 SPOT="" SPOT_BLOCK="" d nb below
    echo "-- interact $label at $CX $CY $CZ: block=$(ctl block "$CX" "$CY" "$CZ" | jq -r '.block // ""')"
    for d in "1 0" "-1 0" "0 1" "0 -1" "1 1" "1 -1" "-1 1" "-1 -1" "2 0" "-2 0" "0 2" "0 -2" "0 0"; do
        set -- $d
        if [ "$1" = 0 ] && [ "$2" = 0 ]; then
            nb=$(ctl block "$CX" $((CY + 1)) "$CZ" | jq -r '.block // ""')
            echo "   above $CX $((CY+1)) $CZ = $nb"
            continue
        fi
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

probe_site() { # id z half tag candidates...
    local id=$1 z=$2 half=$3 tag=$4; shift 4
    echo "== $id probe at 0 $z half=$half =="
    far_site 0 "$z" 112
    centre_top 0 "$z" "${tag}-before"
    local blk B A
    for blk in "$@"; do
        B=$(wide_scan "$blk" 0 "$z" "$half"); echo "BEFORE_${tag}_${blk}=$B"
    done
    echo "place: $(ctl command "place structure mss:$id 0 100 $z" | jq -r '.chat | join("\n")')"
    ctl wait 60 >/dev/null
    ctl command "tp @s 0 100 $z" >/dev/null; ctl wait 60 >/dev/null
    centre_top 0 "$z" "${tag}-after"
    for blk in "$@"; do
        A=$(wide_scan "$blk" 0 "$z" "$half"); echo "AFTER_${tag}_${blk}=$A"
    done
    echo "$id containers:"
    CCH=$(scan_containers 0 "$z" "$half" | tr ';' '\n' | sort -t' ' -k2,2n -k1,1n -k3,3n)
    echo "$CCH"
    echo "container count: $(echo "$CCH" | grep -c .)"
    while read -r CX CY CZ rest; do
        [ -n "${CX:-}" ] || continue
        interact_chest "$CX" "$CY" "$CZ" "${tag} $rest"
    done <<<"$CCH"
}

probe_site leaf_hollow 13600 96 leaf oak_wood moss_block mud stripped_spruce_wood oak_leaves stone tuff
probe_site spruce_huts 14000 32 spruce snow_block spruce_wood spruce_stairs packed_ice blue_ice cobblestone oak_planks dark_oak_stairs stone

echo "probe done"

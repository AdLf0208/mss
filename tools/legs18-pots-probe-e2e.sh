#!/usr/bin/env bash
# Gate probe for slice mss-pots (legs18): pot-opening routes at the taiga
# decorated pot + unrolled-loot-table census sources. Variants stated
# BEFORE play, in this order (non-destructive first, break last):
#   V0 baseline: block read, `data get block`, `ctl container` on the pot.
#   V1 empty-hand interact from the air stand cell -6/231/14399.
#   V2 sneak interact (--sneak), empty hand.
#   V3 use-item-on-pot: give minecraft:dirt, select it, interact (no sneak);
#      then V3b the same with --sneak. After each: screen/container/data get.
#   V4 break the pot (`ctl break`), then entities + collect + inventory.
# Pin citations (11cd443): game/blocks/decorated_pot.rs unpack_loot rolls the
# pot table into a single `item` (lines 24-58), pot_tag is only called on the
# item branch (line 154), the empty-hand branch only wobbles (138-152), and
# decorated_pot has no StockItemContainer (horizon-client-render
# containers.rs test list), so `ctl container` should answer
# "no container there" (runtime/blockctl.rs:146). spill.rs PreRemove for
# decorated_pot unpacks and drops the contents when the block is removed.
# Census before play (tools/nbt.py over all content templates): 28 loot
# tables; proven in legs1-17: abandoned, crystal, empty, general,
# houses_common, houses_rare, houses_uncommon, rare (8). Remaining 20:
# castle_tower_top (1 chest in 1_21_0/castle_tower_top.nbt [16,0,14]),
# junk (barrels in calcite_house/castle_tower/diorite_house/large_tower,
# chest in palm_island), sparse (barrels in calcite_house/castle_tower/
# large_tower/white_house, chest in jungle), stash (barrels only in
# large_tower outside arena), pots/{desert,jungle,swamp,taiga,tower,volcano}
# (decorated pots in desert_pyramid/jungle/mangrove+muddy/taiga/small_tower/
# volcano), and 10 arena-only tables (arena, arena_amethyst_cove,
# arena_dungeon_chest, arena_mossy_hallway_chest, arena/trial_spawner/{key,
# consumables,ominous_key,ominous_consumables}, arena/{vault,vault_ominous})
# whose only sources sit inside blocked mss:arena.
# This probe therefore also scans+interacts the containers of castle_tower
# (0/10800), calcite_house (0/4400) and the barrels of large_tower (0/8800)
# to find openable junk/sparse/stash/castle_tower_top sites for main legs.
set -uo pipefail
CLONE=${CLONE:-/home/adlf/Desktop/all_the_mods_10_rust_rewrite}
EVIDENCE=${EVIDENCE:-$CLONE/ports/_shared/evidence/mss}
CTL=${CTL:-/home/adlf/.cache/horizon-e2e/11cd443/mss/horizon-ctl}
GAME=${GAME:-/home/adlf/.cache/horizon-e2e/11cd443/mss/horizon-client}
RES=${RES:-${HORIZON_RES:-/home/adlf/.cache/horizon-e2e/root/data/horizon-launcher/versions/nightly-2026-12-06-11cd443/.local/horizon-client/26.3}}
LEG=legs18-pots-probe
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

far_site() { # x z half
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

scan_containers() { # ax az half
    local ax=$1 az=$2 half=$3 bx bz y1 resp found
    bx=$((ax - half))
    while [ "$bx" -lt $((ax + half)) ]; do
        bz=$((az - half))
        while [ "$bz" -lt $((az + half)) ]; do
            for y1 in 32 64 96 128 160 192 224 256 288; do
                resp=$(ctl blocks "$bx" "$y1" "$bz" $((bx + 31)) $((y1 + 31)) $((bz + 31)))
                found=$(echo "$resp" | jq -r '.blocks[]? | select(.[3] | startswith("minecraft:chest") or startswith("minecraft:barrel") or startswith("minecraft:decorated_pot")) | "\(.[0]) \(.[1]) \(.[2]) \(.[3])"' | tr '\n' ';')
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
    echo "   stacks: $(echo "$CONTAINER" | jq '[.slots[]? | select(. != null)] | length' 2>/dev/null || echo parse-error)"
    echo "   ids: $(echo "$CONTAINER" | jq -r '[.slots[]? | select(. != null) | .item] | unique | join(" ")' 2>/dev/null || echo parse-error)"
    echo "   detail: $(echo "$CONTAINER" | jq -c '[.slots[]? | select(. != null)]' 2>/dev/null || echo parse-error)"
    ctl close >/dev/null 2>&1 || true
}

# ---------------------------------------------------------------- pot gate
echo "== POT GATE: taiga decorated pot (mss:pots/taiga) =="
far_site 0 14400 112
echo "place taiga: $(ctl command "place structure mss:taiga 0 100 14400" | jq -r '.chat | join("\n")')"
ctl command "tp @s 0 100 14400" >/dev/null; ctl wait 60 >/dev/null
PX=-7; PY=231; PZ=14399; SX=-6; SZ=14399
echo "pot block: $(ctl block $PX $PY $PZ)"
echo "stand cell block: $(ctl block $SX $PY $SZ) below: $(ctl block $SX $((PY-1)) $SZ)"
echo "pot neighbours: west=$(ctl block $((PX-1)) $PY $PZ | jq -r .block) east=$(ctl block $SX $PY $SZ | jq -r .block) above=$(ctl block $PX $((PY+1)) $PZ | jq -r .block) below=$(ctl block $PX $((PY-1)) $PZ | jq -r .block)"

data_get() { ctl command "data get block $PX $PY $PZ" | jq -r '.chat | join("\n")'; }
pot_reads() { # label
    echo "[$1] screen: $(ctl screen | jq -c '{screen:.screen,title:.title}' 2>/dev/null || ctl screen)"
    echo "[$1] container: $(ctl container $PX $PY $PZ)"
    echo "[$1] data get block: $(data_get)"
    echo "[$1] held/inventory: $(ctl inventory | jq -c '[.. | objects | select(has("item")) | {item,count}] | unique' 2>/dev/null || ctl inventory)"
}
stand() {
    ctl command "tp @s $SX $PY $SZ" >/dev/null; ctl wait 5 >/dev/null
    echo "player: $(ctl state | jq -c '.player.position')"
    echo "look-at-block pot: $(ctl look-at-block $PX $PY $PZ)"
}
echo "-- V0 baseline (packed?)"
pot_reads V0
echo "-- V1 empty-hand interact from stand $SX $PY $SZ"
stand
echo "V1 interact: $(ctl interact $PX $PY $PZ)"
ctl wait 10 >/dev/null
pot_reads V1
echo "-- V2 sneak interact, empty hand"
stand
echo "V2 interact --sneak: $(ctl interact $PX $PY $PZ --sneak)"
ctl wait 10 >/dev/null
pot_reads V2
echo "-- V3 use-item-on-pot: give dirt, select, interact"
echo "give(cmd): $(ctl command "give @s minecraft:dirt 1" | jq -r '.chat | join("\n")')"
ctl wait 5 >/dev/null
echo "select: $(ctl select 1 2>/dev/null || ctl select minecraft:dirt)"
echo "held after give: $(ctl inventory | jq -c '[.hotbar[]?,.inventory[]?] | select(. != null)' 2>/dev/null || true)"
stand
echo "V3 interact (dirt held): $(ctl interact $PX $PY $PZ)"
ctl wait 10 >/dev/null
pot_reads V3
echo "-- V3b sneak interact with dirt held"
stand
echo "V3b interact --sneak: $(ctl interact $PX $PY $PZ --sneak)"
ctl wait 10 >/dev/null
pot_reads V3b
echo "-- V3c item-replace read attempt (container.0)"
echo "item replace: $(ctl command "item replace block $PX $PY $PZ container.0" | jq -r '.chat | join("\n")')"
pot_reads V3c
echo "-- V4 break the pot"
echo "entities before break (item kind): $(ctl entities | jq -c '[.. | objects | select(.kind? == "item" or .type? == "minecraft:item")] | .[0:10]' 2>/dev/null || ctl entities | head -c 600)"
stand
echo "V4 break: $(ctl break $PX $PY $PZ --timeout 20)"
ctl wait 30 >/dev/null
echo "pot block after break: $(ctl block $PX $PY $PZ)"
echo "entities after break raw-head: $(ctl entities | head -c 1500)"
echo "entities item-filtered: $(ctl entities | jq -c '[.. | objects | select((.item? // "") != "" or (.kind? == "item"))] | .[0:20]' 2>/dev/null || echo parse-skip)"
echo "collect: $(ctl collect 8)"
ctl wait 20 >/dev/null
echo "inventory after collect: $(ctl inventory)"
echo "pot block final: $(ctl block $PX $PY $PZ)"

# ------------------------------------------------- unrolled-table sources
probe_containers() { # id z half label filter-substr(optional)
    local id=$1 z=$2 half=$3 label=$4 filt=${5:-}
    echo "== $label: place mss:$id at 0 $z half=$half =="
    far_site 0 "$z" 112
    echo "place: $(ctl command "place structure mss:$id 0 100 $z" | jq -r '.chat | join("\n")')"
    ctl wait 60 >/dev/null
    ctl command "tp @s 0 100 $z" >/dev/null; ctl wait 60 >/dev/null
    CCH=$(scan_containers 0 "$z" "$half" | tr ';' '\n' | sort -t' ' -k2,2n -k1,1n -k3,3n)
    echo "$CCH"
    echo "container count: $(echo "$CCH" | grep -c .)"
    while read -r CX CY CZ rest; do
        [ -n "${CX:-}" ] || continue
        if [ -n "$filt" ] && ! echo "$rest" | grep -q "$filt"; then continue; fi
        interact_chest "$CX" "$CY" "$CZ" "${label} $rest"
    done <<<"$CCH"
}

probe_containers castle_tower 10800 32 castle10800
probe_containers calcite_house 4400 32 calcite4400
probe_containers large_tower 8800 96 largetower8800 barrel

echo "probe done"

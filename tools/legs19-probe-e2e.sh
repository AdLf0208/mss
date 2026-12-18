#!/usr/bin/env bash
# Probe for slice mss-legs19 (spawner processors) + gate re-probes, pin 11cd443.
# One world, reporting only (exit 0) except SELFTEST=1, which inverts the
# castle_ruin in-range assertion (FAIL + EXIT:1).
#   G1 arena: ONE fresh site (0/14800) — place reply + signature counts.
#   G2 pots: taiga at 0/14400 — data get the pot at -7/231/14399.
#   V vanilla differential: a setblock spawner at 0/15200 — data get (does a
#      vanilla-placed spawner expose a block entity?) + activation poll.
#      Distinguishes a pin data-get blind spot from an mss placement loss.
#   S castle_ruin spawners at 0/11600 (expect minecraft:cave_spider, weight
#      1.0; template spawners [22,18,23] [16,20,24] [14,23,29]): census
#      (block + data get per spawner), OUT-OF-RANGE control first (~24 blocks
#      from the chosen spawner, outside RequiredPlayerRange 16, inside the
#      32-block query radius), then IN-RANGE activation poll (adjacent cell).
#   S2 nether_portal spawners at 0/13200 (expect minecraft:piglin_brute).
# Counts are parsed from .entities[] only (the reply root echoes the queried
# type, so a recursive count would always read >= 1 — first legs19 run).
# Gamerule spawn_mobs false throughout (ambient suppression); the pin
# spawner tick does not read spawn_mobs (game/mobs/spawner.rs).
set -uo pipefail
CLONE=${CLONE:-/home/adlf/Desktop/all_the_mods_10_rust_rewrite}
EVIDENCE=${EVIDENCE:-$CLONE/ports/_shared/evidence/mss}
CTL=${CTL:-/home/adlf/.cache/horizon-e2e/11cd443/mss/horizon-ctl}
GAME=${GAME:-/home/adlf/.cache/horizon-e2e/11cd443/mss/horizon-client}
RES=${RES:-${HORIZON_RES:-/home/adlf/.cache/horizon-e2e/root/data/horizon-launcher/versions/nightly-2026-12-06-11cd443/.local/horizon-client/26.3}}
SELFTEST=${SELFTEST:-0}
LEG=legs19-probe
if [ "$SELFTEST" = 1 ]; then LEG=legs19-probe-selftest; fi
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
fail() { echo "FAIL: $*" >&2; exit 1; }
ctl launch --game "$GAME" --headless --resources "$RES" --no-pause >/dev/null
[ -S "$SOCK" ] || { echo "FAIL: the game did not start" >&2; exit 1; }
echo "release: $(ctl hello | jq -r '.release')"
ctl open MssWorld 20261105 creative >/dev/null
ctl wait-ready 400 >/dev/null
ctl command "gamerule spawn_mobs false" >/dev/null
echo "gamerule spawner_blocks_work query: $(ctl command "gamerule spawner_blocks_work" | jq -r '.chat | join("\n")')"
ctl command "gamerule spawner_blocks_work true" >/dev/null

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

# Parsed type-filtered count: entries of .entities[] whose type/id matches.
# Sets globals MOB_COUNT (filtered) and MOB_TOTAL (all returned entries).
mob_count() { # type radius
    local resp n tot
    resp=$(ctl entities "$2" "$1" 2>/dev/null || echo '{}')
    n=$(echo "$resp" | jq --arg t "$1" '[.entities[]? | select((.type // .id // "") == $t)] | length' 2>/dev/null || echo parse-error)
    tot=$(echo "$resp" | jq '[.entities[]?] | length' 2>/dev/null || echo parse-error)
    MOB_COUNT=$n; MOB_TOTAL=$tot
    echo "   mob_count type=$1 radius=$2 filtered=$n total_returned=$tot raw_head: $(echo "$resp" | head -c 500)"
}

scan_blocks() { # ax az half substr
    local ax=$1 az=$2 half=$3 sub=$4 bx bz y1 resp found
    bx=$((ax - half))
    while [ "$bx" -lt $((ax + half)) ]; do
        bz=$((az - half))
        while [ "$bz" -lt $((az + half)) ]; do
            for y1 in 32 64 96 128 160 192 224 256 288; do
                resp=$(ctl blocks "$bx" "$y1" "$bz" $((bx + 31)) $((y1 + 31)) $((bz + 31)))
                found=$(echo "$resp" | jq -r --arg s "$sub" '.blocks[]? | select(.[3] | startswith($s)) | "\(.[0]) \(.[1]) \(.[2]) \(.[3])"' | tr '\n' ';')
                [ -n "$found" ] && echo "$found"
            done
            bz=$((bz + 32))
        done
        bx=$((bx + 32))
    done
}

data_get_block() { ctl command "data get block $1 $2 $3" | jq -r '.chat | join("\n")'; }

stand_next_to() { # x y z label -> last stdout line "SX SY SZ"
    local X=$1 Y=$2 Z=$3 label=$4 d nb below SX="" SZ="" SB=""
    for d in "1 0" "-1 0" "0 1" "0 -1" "1 1" "1 -1" "-1 1" "-1 -1" "2 0" "-2 0" "0 2" "0 -2"; do
        set -- $d
        nb=$(ctl block $((X + $1)) "$Y" $((Z + $2)) | jq -r '.block // ""')
        below=$(ctl block $((X + $1)) $((Y - 1)) $((Z + $2)) | jq -r '.block // ""')
        echo "   $label neighbour $((X + $1)) $Y $((Z + $2)) = $nb below=$below"
        case "$nb" in
            minecraft:air|minecraft:moss_carpet|minecraft:short_grass|minecraft:tall_grass|minecraft:snow|minecraft:cave_air)
                if [ -z "$SX" ]; then SX=$((X + $1)); SZ=$((Z + $2)); SB=$nb; fi ;;
        esac
    done
    if [ -z "$SX" ]; then
        SX=$((X + 1)); SZ=$Z; SB="(cleared)"
        echo "   $label: no passable neighbour; clearing $SX $Y $SZ: $(ctl command "setblock $SX $Y $SZ minecraft:air" | jq -r '.chat | join("\n")')"
    fi
    below=$(ctl block "$SX" $((Y - 1)) "$SZ" | jq -r '.block // ""')
    if [ "$below" = "minecraft:air" ] || [ "$below" = "minecraft:cave_air" ] || [ -z "$below" ]; then
        echo "   $label floor: $(ctl command "setblock $SX $((Y - 1)) $SZ minecraft:stone" | jq -r '.chat | join("\n")')"
        below=$(ctl block "$SX" $((Y - 1)) "$SZ" | jq -r '.block // ""')
    fi
    echo "   $label stand cell $SX $Y $SZ = $SB below=$below"
    echo "$SX $Y $SZ"
}

goto_cell() { # x y z label
    echo "tp $4: $(ctl command "tp @s $1 $2 $3" | jq -r '.chat | join("\n")')"
    ctl wait 10 >/dev/null
    echo "player after tp $4: $(ctl state | jq -c '.player.position')"
}

# Polls until MOB_COUNT > 0 or max ticks spent; sets POLL_FINAL.
poll_mob() { # type label max_ticks step
    local t=$1 label=$2 max=$3 step=$4 waited=0
    POLL_FINAL=parse-error
    while [ "$waited" -lt "$max" ]; do
        ctl wait "$step" >/dev/null
        waited=$((waited + step))
        mob_count "$t" 32
        echo "   poll $label waited=${waited}t filtered=$MOB_COUNT total=$MOB_TOTAL"
        POLL_FINAL=$MOB_COUNT
        if [ "$MOB_COUNT" != "parse-error" ] && [ "$MOB_COUNT" -gt 0 ] 2>/dev/null; then break; fi
    done
}

control_cell() { # sx sy sz label: stands the player 24 south of (sx,sy,sz), floored+cleared
    local CX=$1 CY=$2 CZ=$(( $3 + 24 )) label=$4 CBLOCK CB
    echo "control cell $CX $CY $CZ: block=$(ctl block "$CX" "$CY" "$CZ" | jq -r '.block // ""') below=$(ctl block "$CX" $((CY - 1)) "$CZ" | jq -r '.block // ""')"
    CB=$(ctl block "$CX" $((CY - 1)) "$CZ" | jq -r '.block // ""')
    if [ "$CB" = "minecraft:air" ] || [ "$CB" = "minecraft:cave_air" ] || [ -z "$CB" ]; then
        echo "control floor: $(ctl command "setblock $CX $((CY - 1)) $CZ minecraft:stone" | jq -r '.chat | join("\n")')"
    fi
    CBLOCK=$(ctl block "$CX" "$CY" "$CZ" | jq -r '.block // ""')
    if [ "$CBLOCK" != "minecraft:air" ] && [ "$CBLOCK" != "minecraft:cave_air" ] && [ -n "$CBLOCK" ]; then
        echo "control cell occupied ($CBLOCK); clearing: $(ctl command "setblock $CX $CY $CZ minecraft:air" | jq -r '.chat | join("\n")')"
    fi
    goto_cell "$CX" "$CY" "$CZ" "$label(out-of-range)"
}

# ---------------------------------------------------------------- G1 arena
echo "== G1 ARENA GATE: one fresh site 0/14800 =="
far_site 0 14800 80
echo "arena before: white_wool96=$(ctl find-block white_wool 96 | jq -r '.count') trial_spawner96=$(ctl find-block trial_spawner 96 | jq -r '.count') vault96=$(ctl find-block vault 96 | jq -r '.count')"
echo "arena place reply: $(ctl command "place structure mss:arena 0 100 14800" | jq -r '.chat | join("\n")')"
ctl wait 120 >/dev/null
ctl command "tp @s 0 150 14800" >/dev/null; ctl wait 20 >/dev/null
echo "arena after: white_wool96=$(ctl find-block white_wool 96 | jq -r '.count') trial_spawner96=$(ctl find-block trial_spawner 96 | jq -r '.count') vault96=$(ctl find-block vault 96 | jq -r '.count')"
echo "block_entities in state: $(ctl state | jq -c '.block_entities // .world.block_entities // {}' 2>/dev/null | head -c 400)"

# ---------------------------------------------------------------- G2 pots
echo "== G2 POTS GATE: taiga pot data-get =="
far_site 0 14400 112
echo "place taiga: $(ctl command "place structure mss:taiga 0 100 14400" | jq -r '.chat | join("\n")')"
ctl command "tp @s 0 100 14400" >/dev/null; ctl wait 60 >/dev/null
echo "pot block -7/231/14399: $(ctl block -7 231 14399)"
echo "pot data get block: $(data_get_block -7 231 14399)"
echo "pot container read: $(ctl container -7 231 14399)"
echo "G2 verdict above (surviving LootTable would lift blocked(pot-loot-table-lost-at-placement))"

# ---------------------------------------------------------------- V vanilla differential
echo "== V VANILLA SPAWNER DIFFERENTIAL: setblock spawner =="
far_site 0 15200 80
echo "floor: $(ctl command "setblock 0 199 15200 minecraft:stone" | jq -r '.chat | join("\n")')"
echo "spawner: $(ctl command "setblock 0 200 15200 minecraft:spawner" | jq -r '.chat | join("\n")')"
ctl wait 20 >/dev/null
echo "vanilla spawner block: $(ctl block 0 200 15200)"
echo "vanilla spawner data get: $(data_get_block 0 200 15200)"
echo "vanilla spawner data-merge full processor NBT attempt: $(ctl command "data merge block 0 200 15200 {SpawnData:{entity:{id:\"minecraft:cave_spider\"}},SpawnPotentials:[{data:{entity:{id:\"minecraft:cave_spider\"}},weight:1}]}" | jq -r '.chat | join("\n")')"
echo "vanilla spawner data get after merge: $(data_get_block 0 200 15200)"
read -r VAX VAY VAZ <<<"$(stand_next_to 0 200 15200 vanilla | tail -1)"
echo "vanilla stand cell: $VAX $VAY $VAZ"
goto_cell "$VAX" "$VAY" "$VAZ" "vanilla-in-range"
poll_mob minecraft:cave_spider "vanilla-inrange" 1200 100
echo "VANILLA cave_spider final: $POLL_FINAL"
echo "vanilla spawner data get after polls: $(data_get_block 0 200 15200)"
echo "entities unfiltered (radius 16) after: $(ctl entities 16 | head -c 1500)"

# ---------------------------------------------------------------- S castle_ruin
echo "== S CASTLE_RUIN SPAWNERS (expect minecraft:cave_spider) =="
far_site 0 11600 80
echo "place castle_ruin: $(ctl command "place structure mss:castle_ruin 0 100 11600" | jq -r '.chat | join("\n")')"
ctl wait 60 >/dev/null
ctl command "tp @s 0 100 11600" >/dev/null; ctl wait 60 >/dev/null
echo "spawner census (64-box scan):"
SPAWNERS=$(scan_blocks 0 11600 32 "minecraft:spawner" | tr ';' '\n' | grep -v '^$' | sort -k2,2n -k1,1n -k3,3n)
echo "$SPAWNERS"
echo "spawner count: $(echo "$SPAWNERS" | grep -c .)"
while read -r PX PY PZ prest; do
    [ -n "${PX:-}" ] || continue
    echo "spawner at $PX $PY $PZ: block=$(ctl block "$PX" "$PY" "$PZ" | jq -r '.block // ""')"
    echo "  data get: $(data_get_block "$PX" "$PY" "$PZ")"
done <<<"$SPAWNERS"
read -r SX0 SY0 SZ0 _ <<<"$(echo "$SPAWNERS" | head -1)"
echo "activation spawner: $SX0 $SY0 $SZ0"
mob_count minecraft:cave_spider 32
echo "baseline cave_spider filtered=$MOB_COUNT (player at anchor, far out of range)"
control_cell "$SX0" "$SY0" "$SZ0" "castle-control"
echo "control spawner data get: $(data_get_block "$SX0" "$SY0" "$SZ0")"
poll_mob minecraft:cave_spider "castle-control" 600 200
CONTROL_COUNT=$POLL_FINAL
echo "CASTLE CONTROL final cave_spider filtered count (out of range): $CONTROL_COUNT"
read -r AX AY AZ <<<"$(stand_next_to "$SX0" "$SY0" "$SZ0" castle | tail -1)"
echo "in-range stand cell: $AX $AY $AZ"
goto_cell "$AX" "$AY" "$AZ" "castle-in-range"
echo "in-range spawner data get: $(data_get_block "$SX0" "$SY0" "$SZ0")"
poll_mob minecraft:cave_spider "castle-inrange" 1200 100
INRANGE_COUNT=$POLL_FINAL
echo "CASTLE INRANGE final cave_spider filtered count: $INRANGE_COUNT"
echo "entities type-filtered raw after in-range: $(ctl entities 32 minecraft:cave_spider | head -c 1500)"
echo "in-range spawner data get after polls: $(data_get_block "$SX0" "$SY0" "$SZ0")"
if [ "$INRANGE_COUNT" != "parse-error" ] && [ "$INRANGE_COUNT" -gt 0 ] 2>/dev/null && [ "$CONTROL_COUNT" = 0 ]; then
    echo "SPAWNER_VERDICT castle_ruin POSITIVE: cave_spider spawned in range ($INRANGE_COUNT), control 0"
    CASTLE_VERDICT=positive
else
    echo "SPAWNER_VERDICT castle_ruin BLOCKED-GAP: control=$CONTROL_COUNT inrange=$INRANGE_COUNT"
    CASTLE_VERDICT=blocked
fi
if [ "$SELFTEST" = 1 ]; then
    # Mirror of SELFTEST=structure: assert the positive spawner-BE reading
    # (data get shows a cave_spider SpawnData). At this pin the placed
    # spawner has no block entity, so this fails EXIT:1 — proving the
    # census check above is alive. (If a future pin restores the BE, this
    # inversion stops firing and the verdict lines above say positive.)
    FIRSTDG=$(data_get_block "$SX0" "$SY0" "$SZ0")
    echo "SELFTEST spawner data get: $FIRSTDG"
    case "$FIRSTDG" in
        *cave_spider*) echo "SELFTEST: spawner BE now carries cave_spider; inversion did not fire (see verdict above)" ;;
        *) fail "SELFTEST: placed castle_ruin spawner at $SX0 $SY0 $SZ0 exposes no cave_spider SpawnData (data get: $FIRSTDG), so the census assertion is alive" ;;
    esac
fi

# ---------------------------------------------------------------- S2 nether_portal
echo "== S2 NETHER_PORTAL SPAWNERS (expect minecraft:piglin_brute) =="
far_site 0 13200 80
echo "place nether_portal: $(ctl command "place structure mss:nether_portal 0 100 13200" | jq -r '.chat | join("\n")')"
ctl wait 60 >/dev/null
ctl command "tp @s 0 100 13200" >/dev/null; ctl wait 60 >/dev/null
echo "spawner census (64-box scan):"
NSPAWNERS=$(scan_blocks 0 13200 32 "minecraft:spawner" | tr ';' '\n' | grep -v '^$' | sort -k2,2n -k1,1n -k3,3n)
echo "$NSPAWNERS"
echo "spawner count: $(echo "$NSPAWNERS" | grep -c .)"
while read -r PX PY PZ prest; do
    [ -n "${PX:-}" ] || continue
    echo "spawner at $PX $PY $PZ: block=$(ctl block "$PX" "$PY" "$PZ" | jq -r '.block // ""')"
    echo "  data get: $(data_get_block "$PX" "$PY" "$PZ")"
done <<<"$NSPAWNERS"
read -r NX0 NY0 NZ0 _ <<<"$(echo "$NSPAWNERS" | head -1)"
echo "activation spawner: $NX0 $NY0 $NZ0"
mob_count minecraft:piglin_brute 32
echo "baseline piglin_brute filtered=$MOB_COUNT (player at anchor, far out of range)"
control_cell "$NX0" "$NY0" "$NZ0" "nether-control"
poll_mob minecraft:piglin_brute "nether-control" 600 200
NCONTROL_COUNT=$POLL_FINAL
echo "NETHER CONTROL final piglin_brute filtered count (out of range): $NCONTROL_COUNT"
read -r NAX NAY NAZ <<<"$(stand_next_to "$NX0" "$NY0" "$NZ0" nether | tail -1)"
echo "in-range stand cell: $NAX $NAY $NAZ"
goto_cell "$NAX" "$NAY" "$NAZ" "nether-in-range"
poll_mob minecraft:piglin_brute "nether-inrange" 1200 100
NINRANGE_COUNT=$POLL_FINAL
echo "NETHER INRANGE final piglin_brute filtered count: $NINRANGE_COUNT"
echo "entities type-filtered raw after in-range: $(ctl entities 32 minecraft:piglin_brute | head -c 1500)"
if [ "$NINRANGE_COUNT" != "parse-error" ] && [ "$NINRANGE_COUNT" -gt 0 ] 2>/dev/null && [ "$NCONTROL_COUNT" = 0 ]; then
    echo "SPAWNER_VERDICT nether_portal POSITIVE: piglin_brute spawned in range ($NINRANGE_COUNT), control 0"
else
    echo "SPAWNER_VERDICT nether_portal BLOCKED-GAP: control=$NCONTROL_COUNT inrange=$NINRANGE_COUNT"
fi

echo "probe done: castle=$CASTLE_VERDICT (see SPAWNER_VERDICT lines for both structures)"

# ================================================================ top-up: pin-gap re-probes
# Re-probe the three families the port records blocked, each with the
# concrete check from notes.md `## Next slice`, on this pin:
#  1. mss:arena            -> fresh site 0/16000: place reply + 96-radius
#                             white_wool/trial_spawner/vault signature counts
#                             (the pin assembler returns None at the ten
#                             probed sites if nothing changed);
#  2. mss:pots/*           -> fresh taiga 0/16400: the placed decorated pot's
#                             saved tag (`data get block`): if a LootTable
#                             survives, insert a held dirt item, assert the
#                             parsed item id is in the carried
#                             mss:pots/taiga union, then break it and assert
#                             the same id drops;
#  3. spawner processors   -> fresh castle_ruin 0/16800: every placed
#                             spawner's saved tag: if a SpawnData survives,
#                             stand in its activation range and assert the
#                             type-filtered cave_spider count rises above
#                             the out-of-range control (legs19b proved the
#                             pin's spawner tick itself spawns).
# A family still lost at placement prints a `TOPUP ...: blocked` verdict and
# the run continues (evidence-only). If a family lands, its full assertion
# runs and fails the run when it does not hold.
say "TOPUP. pin-gap re-probes (arena placement, pot loot table, spawner block entity)"
TOPUP_VERDICTS=""

fb96() { ctl find-block "$1" 96 | jq -r '.count'; }
data_get_block() { ctl command "data get block $1 $2 $3" | jq -r '.chat | join("\n")'; }
scan_blocks() { # ax az half substr: "x y z block;" per found block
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
mob_count() { # type radius: parsed .entities[] only (the reply root echoes the type)
    local resp
    resp=$(ctl entities "$2" "$1" 2>/dev/null || echo '{}')
    MOB_COUNT=$(echo "$resp" | jq --arg t "$1" '[.entities[]? | select((.type // .id // "") == $t)] | length' 2>/dev/null || echo parse-error)
    echo "   mob_count type=$1 radius=$2 filtered=$MOB_COUNT raw_head: $(echo "$resp" | head -c 400)"
}
poll_mob() { # type label max_ticks step: sets POLL_FINAL
    local t=$1 label=$2 max=$3 step=$4 waited=0
    POLL_FINAL=parse-error
    while [ "$waited" -lt "$max" ]; do
        ctl wait "$step" >/dev/null
        waited=$((waited + step))
        mob_count "$t" 32
        echo "   poll $label waited=${waited}t filtered=$MOB_COUNT"
        POLL_FINAL=$MOB_COUNT
        if [ "$MOB_COUNT" != "parse-error" ] && [ "$MOB_COUNT" -gt 0 ] 2>/dev/null; then break; fi
    done
}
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
control_cell() { # sx sy sz label: stand 24 south (outside RequiredPlayerRange 16)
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

# ---------------------------------------------------------------- TOPUP-1: mss:arena
say "TOPUP-1. mss:arena at a fresh site 0/16000 (reply + signature counts)"
site 0 16000
AW0=$(fb96 white_wool); AT0=$(fb96 trial_spawner); AV0=$(fb96 vault)
place arena 0 16000
AW=$(fb96 white_wool); AT=$(fb96 trial_spawner); AV=$(fb96 vault)
echo "TOPUP arena: reply='$REPLY'"
echo "TOPUP arena: white_wool $AW0->$AW trial_spawner $AT0->$AT vault $AV0->$AV"
if echo "$REPLY" | grep -q 'Generated structure "mss:arena"'; then
    [ $((AW + AT + AV)) -gt $((AW0 + AT0 + AV0)) ] \
        || fail "TOPUP arena: the engine reported a generated arena but no signature block appeared (wool $AW0->$AW, trial_spawner $AT0->$AT, vault $AV0->$AV)"
    TOPUP_VERDICTS="$TOPUP_VERDICTS arena=landed(wool=$AW,ts=$AT,vault=$AV)"
else
    { [ "$AW" = "$AW0" ] && [ "$AT" = "$AT0" ] && [ "$AV" = "$AV0" ]; } \
        || fail "TOPUP arena: placement failed but a signature changed (wool $AW0->$AW, trial_spawner $AT0->$AT, vault $AV0->$AV)"
    TOPUP_VERDICTS="$TOPUP_VERDICTS arena=blocked(reply-kept)"
fi

# ---------------------------------------------------------------- TOPUP-2: mss:pots/*
say "TOPUP-2. mss:pots/* loot table survival (fresh taiga 0/16400)"
site 0 16400
place taiga 0 16400
echo "$REPLY" | grep -q 'Generated structure "mss:taiga"' || fail "TOPUP pots: mss:taiga did not place at 0/16400: $REPLY"
POTS=$(scan_blocks 0 16400 32 "minecraft:decorated_pot" | tr ';' '\n' | grep -v '^$' | head -1)
[ -n "$POTS" ] || fail "TOPUP pots: the placed taiga carries no decorated_pot in the 64-box"
read -r PX PY PZ _ <<<"$POTS"
POT_TAG=$(data_get_block "$PX" "$PY" "$PZ")
echo "TOPUP pot at $PX $PY $PZ: block=$(ctl block "$PX" "$PY" "$PZ" | jq -r '.block // ""')"
echo "TOPUP pot data get: $POT_TAG"
if echo "$POT_TAG" | grep -q 'LootTable'; then
    POT_UNION="minecraft:bone minecraft:coal minecraft:emerald minecraft:iron_nugget minecraft:leather minecraft:rabbit_hide minecraft:spruce_sapling minecraft:sweet_berries"
    ctl give minecraft:dirt 3 >/dev/null
    ctl select minecraft:dirt >/dev/null
    read -r SX SY SZ <<<"$(stand_next_to "$PX" "$PY" "$PZ" pot | tail -1)"
    goto_cell "$SX" "$SY" "$SZ" pot
    echo "pot interact: $(ctl interact "$PX" "$PY" "$PZ")"
    ctl wait 5 >/dev/null
    POT_AFTER=$(data_get_block "$PX" "$PY" "$PZ")
    echo "TOPUP pot data after insert: $POT_AFTER"
    POT_ITEM=$(echo "$POT_AFTER" | grep -o 'item:{[^}]*}' | head -1 | grep -o 'id:"[^"]*"' | head -1 | sed 's/id:"\([^"]*\)"/\1/' || true)
    [ -n "$POT_ITEM" ] || fail "TOPUP pots: a surviving LootTable but no item id in the pot's tag after the insert: $POT_AFTER"
    case " $POT_UNION " in *" $POT_ITEM "*) ;; *) fail "TOPUP pots: the pot holds $POT_ITEM, outside the carried mss:pots/taiga union" ;; esac
    echo "pot break: $(ctl break "$PX" "$PY" "$PZ" --timeout 30)"
    ctl collect 8 >/dev/null 2>&1 || true
    INV_RAW=$(ctl inventory)
    POT_HELD=$(echo "$INV_RAW" | jq -r --arg i "$POT_ITEM" '.counts[$i] // 0')
    echo "TOPUP pot drop: $POT_ITEM count in the inventory after collect = $POT_HELD (counts: $(echo "$INV_RAW" | jq -c '.counts' | head -c 600))"
    [ "$POT_HELD" != "0" ] \
        || fail "TOPUP pots: the pot item $POT_ITEM did not drop into the inventory on break (count=$POT_HELD)"
    TOPUP_VERDICTS="$TOPUP_VERDICTS pots=landed(item=$POT_ITEM)"
else
    ctl container "$PX" "$PY" "$PZ" 2>&1 | head -1 || true
    TOPUP_VERDICTS="$TOPUP_VERDICTS pots=blocked(no-LootTable)"
fi

# ---------------------------------------------------------------- TOPUP-3: spawner processors
say "TOPUP-3. spawner block entity survival (fresh castle_ruin 0/16800)"
site 0 16800
place castle_ruin 0 16800
echo "$REPLY" | grep -q 'Generated structure "mss:castle_ruin"' || fail "TOPUP spawner: mss:castle_ruin did not place at 0/16800: $REPLY"
SPAWNERS=$(scan_blocks 0 16800 32 "minecraft:spawner" | tr ';' '\n' | grep -v '^$' | sort -k2,2n -k1,1n -k3,3n)
echo "TOPUP spawner census (64-box):"
echo "$SPAWNERS"
SP_COUNT=$(echo "$SPAWNERS" | grep -c . || true)
[ "$SP_COUNT" -ge 1 ] || fail "TOPUP spawner: the placed castle_ruin carries no spawner in the 64-box"
BE_SEEN=0
while read -r SPX SPY SPZ SPBLK; do
    [ -n "${SPX:-}" ] || continue
    SP_TAG=$(data_get_block "$SPX" "$SPY" "$SPZ")
    echo "TOPUP spawner $SPX $SPY $SPZ: block=$(ctl block "$SPX" "$SPY" "$SPZ" | jq -r '.block // ""') data: $SP_TAG"
    case "$SP_TAG" in *SpawnData*) BE_SEEN=1 ;; esac
done <<<"$SPAWNERS"
read -r SX0 SY0 SZ0 _ <<<"$(echo "$SPAWNERS" | head -1)"
echo "activation spawner: $SX0 $SY0 $SZ0"
control_cell "$SX0" "$SY0" "$SZ0" "castle-control"
poll_mob minecraft:cave_spider "castle-control" 600 200
CONTROL_COUNT=$POLL_FINAL
echo "CASTLE CONTROL final cave_spider filtered count (out of range): $CONTROL_COUNT"
read -r AX AY AZ <<<"$(stand_next_to "$SX0" "$SY0" "$SZ0" castle | tail -1)"
goto_cell "$AX" "$AY" "$AZ" "castle-in-range"
poll_mob minecraft:cave_spider "castle-inrange" 1200 100
INRANGE_COUNT=$POLL_FINAL
echo "CASTLE INRANGE final cave_spider filtered count: $INRANGE_COUNT"
if [ "$BE_SEEN" = 1 ]; then
    [ "$INRANGE_COUNT" != "parse-error" ] && [ "$INRANGE_COUNT" -gt "$CONTROL_COUNT" ] 2>/dev/null \
        || fail "TOPUP spawner: the placed spawner exposes SpawnData but no cave_spider spawned in range (control=$CONTROL_COUNT in-range=$INRANGE_COUNT)"
    TOPUP_VERDICTS="$TOPUP_VERDICTS spawner=landed(control=$CONTROL_COUNT,in-range=$INRANGE_COUNT)"
else
    TOPUP_VERDICTS="$TOPUP_VERDICTS spawner=blocked(no-SpawnData;control=$CONTROL_COUNT,in-range=$INRANGE_COUNT)"
fi

echo "TOPUP verdicts:$TOPUP_VERDICTS"

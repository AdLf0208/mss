#!/usr/bin/env bash
# Mini-probe for slice mss-legs19: isolate the pin spawner tick from mss
# placement. A vanilla setblock spawner on a real platform (11x11 stone,
# spawner centred), full processor-shaped NBT (SpawnData + SpawnPotentials
# zombie), night, player adjacent. Phases: (a) spawn_mobs false poll 1200t,
# (b) spawn_mobs true poll 1200t. The legs19 main probe measured Delay
# 20 -> 0 with 0 spawns on a single-pillar geometry in daylight; this
# removes geometry, light and the spawn_mobs gate as explanations.
set -uo pipefail
CLONE=${CLONE:-/home/adlf/Desktop/all_the_mods_10_rust_rewrite}
EVIDENCE=${EVIDENCE:-$CLONE/ports/_shared/evidence/mss}
CTL=${CTL:-/home/adlf/.cache/horizon-e2e/11cd443/mss/horizon-ctl}
GAME=${GAME:-/home/adlf/.cache/horizon-e2e/11cd443/mss/horizon-client}
RES=${RES:-${HORIZON_RES:-/home/adlf/.cache/horizon-e2e/root/data/horizon-launcher/versions/nightly-2026-12-06-11cd443/.local/horizon-client/26.3}}
LEG=legs19b-vanilla-probe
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
ctl command "forceload remove all" >/dev/null
echo "forceload: $(ctl command "forceload add -80 15120 80 15280" | jq -r '.chat | join("\n")')"
echo "tp: $(ctl command "tp @s 0 100 15200" | jq -r '.chat | join("\n")')"
ctl wait 200 >/dev/null
echo "platform fill: $(ctl command "fill -5 199 15195 5 199 15205 minecraft:stone" | jq -r '.chat | join("\n")')"
echo "spawner: $(ctl command "setblock 0 200 15200 minecraft:spawner" | jq -r '.chat | join("\n")')"
ctl wait 20 >/dev/null
echo "days: $(ctl command "gamerule do_daylight_cycle false" | jq -r '.chat | join("\n")')"
echo "time: $(ctl command "time set midnight" | jq -r '.chat | join("\n")')"
echo "merge zombie NBT: $(ctl command "data merge block 0 200 15200 {SpawnData:{entity:{id:\"minecraft:zombie\"}},SpawnPotentials:[{data:{entity:{id:\"minecraft:zombie\"}},weight:1}]}" | jq -r '.chat | join("\n")')"
echo "data get: $(ctl command "data get block 0 200 15200" | jq -r '.chat | join("\n")')"
echo "tp stand: $(ctl command "tp @s 1 200 15200" | jq -r '.chat | join("\n")')"
ctl wait 10 >/dev/null
echo "player: $(ctl state | jq -c '.player.position')"
mob_count() { # type radius
    local resp
    resp=$(ctl entities "$2" "$1" 2>/dev/null || echo '{}')
    MOB_COUNT=$(echo "$resp" | jq --arg t "$1" '[.entities[]? | select((.type // .id // "") == $t)] | length' 2>/dev/null || echo parse-error)
    echo "   mob_count $1 r=$2 filtered=$MOB_COUNT raw: $(echo "$resp" | head -c 900)"
}
poll() { # label max step
    local waited=0
    while [ "$waited" -lt "$2" ]; do
        ctl wait "$3" >/dev/null; waited=$((waited + $3))
        mob_count minecraft:zombie 32
        echo "   poll $1 waited=${waited}t zombie=$MOB_COUNT"
        if [ "$MOB_COUNT" != "parse-error" ] && [ "$MOB_COUNT" -gt 0 ] 2>/dev/null; then break; fi
    done
}
mob_count minecraft:zombie 32
echo "baseline zombie filtered=$MOB_COUNT (spawn_mobs false, night, in range, before polls)"
echo "== phase A spawn_mobs false =="
poll A-false 1200 100
echo "PHASE_A zombie final: $MOB_COUNT"
echo "data get after A: $(ctl command "data get block 0 200 15200" | jq -r '.chat | join("\n")')"
echo "entities unfiltered r16 after A: $(ctl entities 16 | head -c 1200)"
echo "== phase B spawn_mobs true =="
echo "set spawn_mobs true: $(ctl command "gamerule spawn_mobs true" | jq -r '.chat | join("\n")')"
poll B-true 1200 100
echo "PHASE_B zombie final: $MOB_COUNT"
echo "data get after B: $(ctl command "data get block 0 200 15200" | jq -r '.chat | join("\n")')"
echo "entities unfiltered r16 after B: $(ctl entities 16 | head -c 2000)"
echo "entities zombie-filtered after B: $(ctl entities 32 minecraft:zombie | head -c 2000)"
if [ "$MOB_COUNT" != "parse-error" ] && [ "$MOB_COUNT" -gt 0 ] 2>/dev/null; then
    echo "VANILLA_TICK_VERDICT POSITIVE: zombie spawned (count $MOB_COUNT)"
else
    echo "VANILLA_TICK_VERDICT ZERO: no zombie in either phase (see Delay reads above)"
fi
echo "mini-probe done"

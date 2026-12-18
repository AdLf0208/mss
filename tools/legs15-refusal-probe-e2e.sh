#!/usr/bin/env bash
# Unmodded-refusal probe for slice mss-legs15: on the control game (the same
# Nightly without the delivered package) every legs-15 structure id must be
# refused by name by /place structure. Reports each refusal; exits 1 if any
# id is accepted or refused with a different message.
set -uo pipefail
CLONE=${CLONE:-/home/adlf/Desktop/all_the_mods_10_rust_rewrite}
EVIDENCE=${EVIDENCE:-$CLONE/ports/_shared/evidence/mss}
CTL=${CTL:-/home/adlf/.cache/horizon-e2e/11cd443/mss/horizon-ctl}
GAME=${GAME:-/home/adlf/.cache/horizon-e2e/11cd443/control/horizon-client}
RES=${RES:-/home/adlf/.cache/horizon-e2e/root/data/horizon-launcher/versions/nightly-2026-12-06-11cd443/.local/horizon-client/26.3}
LEG=legs15-refusal-probe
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
echo "game: $GAME"
ctl open MssWorld 20261105 creative >/dev/null
ctl wait-ready 400 >/dev/null
FAIL=0
for id in cherry_river frozen_pond nether_portal tree_1; do
    REPLY=$(ctl command "place structure mss:$id 0 100 13200" | jq -r '.chat | join("\n")')
    echo "place mss:$id reply: $REPLY"
    if echo "$REPLY" | grep -q "There is no structure with type \"mss:$id\""; then
        echo "REFUSED-BY-NAME mss:$id"
    else
        echo "FAIL: mss:$id was not refused by name on the unmodded game"
        FAIL=1
    fi
done
if [ "$FAIL" = 1 ]; then exit 1; fi
echo "all legs-15 structure ids refused by name on the unmodded game"
echo "probe done"

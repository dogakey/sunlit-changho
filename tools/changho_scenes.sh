#!/bin/bash
# Run fixed-time scenes of app_changho in the headless simulator and capture the screen.
# usage: changho_scenes.sh <device> <name,epoch,tzsec[,sleep[,lang[,step[,wait]]]]>...
set -u
DEV=$1; shift
cd "$(dirname "$0")/.."
KEY=${KEY:-keys/developer_key}
export PATH=$HOME/garmin-sdk/connectiq-sdk-lin-9.3.0/bin:$PATH DISPLAY=:77
OUT=${OUT:-test/scenes}; mkdir -p $OUT
tools/sim_up.sh >/dev/null
for sc in "$@"; do
  IFS=, read NAME EP TZ SLP LANG STEP WAIT <<<"$sc"
  SLP=${SLP:-false}; LANG=${LANG:--1}; STEP=${STEP:-0}; WAIT=${WAIT:-12}
  T=/tmp/app_changho_test; rm -rf $T; mkdir -p $T; cp -r manifest.xml monkey.jungle source resources $T/
  cat > $T/source/TestHook.mc <<HOOK
import Toybox.Lang;
module TestHook {
    const FORCE_EPOCH = $EP;
    const FORCE_TZ_SEC = $TZ;
    const FORCE_STEP = $STEP;
    const FORCE_SLEEP = $SLP;
    const FORCE_LANG = $LANG;
}
HOOK
  monkeyc -d $DEV -f $T/monkey.jungle -y $KEY -o /tmp/changho_test.prg -w >/tmp/changho_build.log 2>&1 || { echo "$NAME BUILD FAIL"; tail -5 /tmp/changho_build.log; continue; }
  LOG=$OUT/${DEV}_${NAME}.log
  timeout 3000 monkeydo /tmp/changho_test.prg $DEV > $LOG 2>&1 &
  PID=$!
  if [ -n "${SWEEP_CMD:-}" ]; then sleep 6; eval "$SWEEP_CMD"; else sleep $WAIT; fi
  python3 -c "from PIL import ImageGrab; ImageGrab.grab(xdisplay=':77').save('$OUT/${DEV}_${NAME}_full.png')"
  kill $PID 2>/dev/null; wait $PID 2>/dev/null
  echo "$NAME: $(grep -ciE 'error|exception' $LOG) errors"
done

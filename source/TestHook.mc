import Toybox.Lang;

// Simulator test switches. All zero/false/-1 in a release build.
// FORCE_EPOCH: fixed UTC epoch seconds (0 = real clock). FORCE_STEP: when > 0, each second of
// wall time advances the shown time by this many seconds from FORCE_EPOCH (whole-day sweeps).
// FORCE_SLEEP draws the sleep screen while awake. FORCE_LANG pins the label language.
module TestHook {
    const FORCE_EPOCH = 0;
    const FORCE_TZ_SEC = 0;
    const FORCE_STEP = 0;
    const FORCE_SLEEP = false;
    const FORCE_LANG = -1;
}

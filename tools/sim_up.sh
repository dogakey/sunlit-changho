#!/bin/bash
# Start a headless Connect IQ simulator on :77 if it is not running.
# CIQ_SIM: simulator AppImage (the SDK's own bin/simulator also works where its libraries exist).
# CIQ_FONTS_CONF: fontconfig file with hinting off; Xvfb runs crash in FreeType hinting otherwise.
export DISPLAY=:77
CIQ_SIM=${CIQ_SIM:?set CIQ_SIM to the Connect IQ simulator binary}
pgrep -x Xvfb -a | grep -q ":77 " || { Xvfb :77 -screen 0 1280x1600x24 >/dev/null 2>&1 & sleep 2; }
if ! ss -ltn | grep -q ":1234 "; then
  FONTCONFIG_FILE=${CIQ_FONTS_CONF:-} nohup "$CIQ_SIM" >/tmp/ciqsim.log 2>&1 &
  for i in $(seq 1 60); do ss -ltn | grep -q ":1234 " && break; sleep 1; done
fi
ss -ltn | grep ":1234 " && echo SIM_UP

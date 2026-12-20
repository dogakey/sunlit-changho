# Sunlit Changho (볕 든 창호)

A Garmin Connect IQ watch face: a hanji paper window (*changho*) at midday, with the shadows of the
lattice and of bamboo outside falling on the paper. The background is soft, as in a photo taken with
the aperture wide open; the hands, the hanging scroll, the seal and the minute ticks stay sharp.

![10:09 in Korean, 10:09 in English, sleep screen at 22:40](docs/screens.png)

- **Hanging scroll** — weekday and date.
- **Red seal** — the time of day, from the sun at your location: 새벽녘 (dawn) until half an hour after
  sunrise, 아침 (morning) until 11:00, 한낮 (midday), 해거름 (dusk) from 90 minutes before to 30 minutes
  after sunset, 저녁 (evening) until 22:00, then 한밤 (night).
- **Hands pass under the scroll and the seal**, as if the paper sat over them; the hands and the scroll
  cast soft shadows.
- **12 display languages** — the weekday and the seal follow the watch language (Korean, English,
  Japanese, Chinese simplified and traditional, Spanish, French, German, Italian, Portuguese, Russian,
  Vietnamese), or a language chosen in the face settings.
- **Sleep screen** — black, with the ticks, the scroll, the seal and the hand outlines in dim colours
  (about 3% of pixels lit). The hour hand is copper with a dot at its tip, the minute hand ivory, so
  they can be told apart where they pass under the scroll. Shifted by a pixel each minute.

Sunrise and sunset come from your last known location (Seoul if none). Everything is computed on the watch.

Devices: 454×454 round AMOLED watches — Approach S70/S72, D2 Mach 2 (Pro), Descent Mk3 51mm,
epix Pro 51mm, fenix 8/8 Pro/9/9 Pro, Forerunner 570/965/970, MARQ (Gen 3), Venu 3/4.

한국어: [README.ko.md](README.ko.md)

## How it works

- `tools/bake_changho_sunlit.py` bakes the whole background (lit hanji, blurred lattice and bamboo
  shadows, darkened edge, minute ticks) into one bitmap, `resources/drawables/bg_changho.png`. No blur
  is done on the watch.
- Drawing order when awake: background → hand shadows → hands → scroll and seal shadows → scroll → seal.
- The weekday, digit and seal glyphs (`resources/fonts/hanji_*`) and the other-language bitmaps
  (`resources/drawables/lang/`) are the same as in
  [changho-cheonmun](https://github.com/dogakey/changho-cheonmun), where the tools that make them live.

## Build

```bash
python3 tools/bake_changho_sunlit.py      # optional, the background is committed
monkeyc -d approachs7047mm -f monkey.jungle -y <your developer key> -o build/sunlit_changho.prg -w
```

## Tests

- `tools/changho_scenes.sh <device> <name,epoch,tz_seconds[,sleep[,lang]]>...` builds the face with a
  fixed time (`source/TestHook.mc`) and captures it in a headless simulator (see `tools/sim_up.sh`).

## License

GPL-2.0-or-later. See [NOTICE](NOTICE) and [LICENSE](LICENSE).

# Style notes

Measured from the two reference films, frame by frame. We match the manner, not the assets: none of
their footage, logos, music or characters is used here.

## What the references do

| | max (closest model) | kit |
|---|---|---|
| Length, rate | 31.6 s, 30 fps | 3:43, 60 fps |
| Picture | 1920x1080, H.264, about 3.0 Mb/s | 1920x1080, H.264, about 3.5 Mb/s |
| Loudness | -14.2 LUFS, range 6.9, peak -1.3 dBTP | -14.0 LUFS, range 2.8, peak -1.1 dBTP |
| Cuts | hard, at 4.8 6.4 8.8 10.0 12.0 13.2 15.2 16.4 24.8 27.2 s | few hard cuts, scenes flow into each other |

**Rhythm (max).** Every cut is a multiple of 0.4 s, which is 150 BPM. A white card holds 1.2 to 1.6 s,
the red card that answers it 2.0 to 3.2 s. Low-end hits sit on a 0.8 s grid with a little syncopation.
Near silence comes right before the reveals (24.5 s and 26.5 to 27.0 s). No stable tempo came out of kit.

**The glitch (max).** The strike-through holds about 5 frames. Then horizontal slices slip further each
frame while the ground goes white, grey, black in about 5 frames. One black frame. The word lands
oversized and in slices, and settles in 8 to 10 frames. Cuts between cards tear for only 2 to 4 frames.

**Colour.** Samples from flat areas:

| Role | Reference | Ours |
|---|---|---|
| Light ground | `#FDFDFD` | `#F6F4EE` paper, a warmer white |
| Dark ground | `#0D0406`, kit `#0B0103` | `#0A0204` |
| Red letters | `#FF453C`, number `#FF413B` | `#FF342C` to `#FF5C46`, cap to foot |
| Halo beside a letter | `#370808` | glow in two widths, 9 px and 84 px at 1080p |
| Hairline rule | `#820C13` | `#841418` |
| Accent on light | orange `#FA5D18` | slate blue `#2B5B8C` for the original's figures |

**Type.** Light cards: a tight neo-grotesque semibold in sentence case. Red cards: a condensed Didone,
titles in capitals. Mono for every label; "REBUILT IN" tracked wide between hairlines. The big number
takes about 20% of the frame height. Text column from x = 136 of 1920; the chart in the right 40%.

## What we use

| Role | Face | Licence |
|---|---|---|
| Blood | Bodoni Moda, display size, squeezed to 80-88% | OFL |
| Paper | Inter Tight SemiBold, tracking -3% | OFL |
| Labels, terminal | JetBrains Mono Medium | OFL |

- **Clock.** 120 BPM at 60 fps: one beat is 0.5 s or 30 frames. Every scene starts on a beat.
- **Two worlds.** The original is always paper, ink and slate. The port is always black, red and glow.
  The original is never made ugly: it is well set, credited, and then answered.
- **Tear.** Our own shader, in slices of 21, 7 and 2 points. The title re-shuffles every 100 ms as it
  breaks. On the red scenes the slices keep one pattern and slide home. Re-shuffling the full-width
  word 20 times a second measured 6 red flashes a second over too large an area; WCAG 2.3.1 allows 3.
- **Reflection.** BLOOD and "New blood." stand on a dark pool. Nothing else does.
- **Motion.** Arrivals ease out exponentially in 0.22 to 0.42 s. After that only a slow push-in moves.
- **Charts.** One shape per figure, each true to scale: rows of code, areas of a square, two lanes on one
  time axis, one level in a vessel. No bar charts, no invented axes.
- **Legibility.** Small text has at least 4.5:1 contrast, large text 3:1. Labels are never under 13 pt on
  the 960-pt canvas (26 px at 1080p). Only the preview tag is smaller, and it is not in the final film.
- **Sound.** Synthesised in the film's own code. Paper: wood knocks and a light glass figure. Blood: kick,
  sub, reese bass. Typed characters tick. Silence at 3.88 to 4.0 s and 34.5 to 35.0 s sets up the two
  reveals. Target -14.5 LUFS, peak at or under -1 dBTP.
- **Marks.** No logo of Nous Research or Hermes, no character. Names appear only as set text.

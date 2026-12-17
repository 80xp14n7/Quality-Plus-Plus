# Quality² + n — More Quality Plus Plus

by 80xp14n7 and AI

Quality squared, plus an arbitrary number (n) of extra tiers. Lineage:
**Puzz1ebox** created the original *Quality++ | Extended Qualities*, **Catalyss**
forked it into *Quality²*, and this repository extends that fork.

It adds 4 new base qualities chained after Legendary — **Mythical**, **Masterwork**,
**Wondrous**, and **Artifactual** — plus a configurable number of procedural
**Transcendent N** qualities (default 120, up to 32767 via the
`qpp-extra-quality-count` startup setting). Each Transcendent tier gets a dynamically
generated, visually distinct icon color (golden-ratio hue stepping), so no two
neighboring tiers look alike.

The goal is to offer more options for late-game resource sinks without divesting far
from the original Factorio intent or art style.

## How quality chances work

Every quality in the chain — vanilla and added alike — uses `next_probability = 1`.
Vanilla tiers keep `chain_probability = 0.1` (like vanilla normal → epic); the mod's
own tiers scale harmonically (see below):

- Chance to upgrade **one** quality level = total quality bonus of the modules.
  With a legendary Quality Module 3 (6.25% quality bonus) that is **6.25% per craft
  at every tier**, including Legendary → Mythical.
- Each **additional** level gained in the same roll uses the current tier's
  `chain_probability`. Mod tiers use harmonic scaling `chain(k) = min((k+1)/(k+2), 0.995)`
  (k = 5 Mythical, 6 Masterwork, … 8 Artifactual, 9+ transcendent), so the cumulative
  cascade telescopes: from an ingredient at chain index s, **P(reach tier k) =
  quality_bonus × (s+2)/(k+1)** (each vanilla hop before it multiplies by 0.1).
  From legendary plates (s = 4) at Q = 100%: 85.7% Masterwork, 66.7% Artifactual,
  46.2% Divine, 28.6% Artifactual +1, 4.65% Transcendent 120. The 0.995 cap keeps the
  chain strictly below 1 at any tier count, so no roll ever teleports to the top; deep
  tiers stay rare but possible. Higher
  tiers are reached by crafting from higher-quality ingredients, since the roll
  starts at the ingredient's quality.

Reference for how final stats are calculated:
https://lua-api.factorio.com/latest/prototypes/QualityPrototype.html

## Stats and modifications

Legendary (vanilla reference): level 5, beacon power 1/6, drill drain 1/6,
science pack drain 95/100.

| Quality    | Level | Beacon power | Drill drain | Science drain | Crafting energy |
|------------|-------|--------------|-------------|---------------|-----------------|
| Mythical   | 6     | 1/8          | 1/8         | 94/100        | 2/3             |
| Masterwork | 7     | 1/10         | 1/10        | 93/100        | 1/2             |
| Wondrous   | 8     | 1/12         | 1/12        | 92/100        | 1/3             |
| Artifactual| 10    | 1/20         | 1/20        | 90/100        | 1/4             |

Named special tiers (first four transcendent qualities; multipliers follow the
transcendent formulas below with N = 1–4):

| Quality   | Level | Beacon power | Drill drain | Science drain        | Crafting energy      |
|-----------|-------|--------------|-------------|----------------------|----------------------|
| Astral    | 11    | 1/21         | 1/21        | max(0.90−0.0003N, 0.80) | max(0.25−0.0005N, 0.10) |
| Ethereal  | 12    | 1/22         | 1/22        | ”                    | ”                    |
| Celestial | 13    | 1/23         | 1/23        | ”                    | ”                    |
| Divine    | 16    | 1/24         | 1/24        | ”                    | ”                    |

Transcendent tiers (N = 1 … `qpp-extra-quality-count`):

- Level: tiered scaling — every 13 tiers, 4 levels are skipped (levels run
  0,1,2,3,5,6,7,8,10,11,12,13,16,17,…). The first four are named **Astral**,
  **Ethereal**, **Celestial**, **Divine**; after that each tier is named
  `<prefix> +n`, e.g. Normal +1 … Divine +1, then Normal +2 …
- Level formula: `level(k) = level(k-1) + gap`, with extra skips after chain
  index ≡ 3, 7 (mod 13) (+1 level) and ≡ 11 (mod 13) (+2 levels)
- Beacon power / drill drain: `1 / (20 + N)`
- Science drain: `max(0.90 − 0.0003·N, 0.80)`
- Crafting energy: `max(0.25 − 0.0005·N, 0.10)`

All qualities can be enabled/disabled and rebalanced through startup settings
(level, next-probability, and the multipliers above for each base quality).

## Built-in compatibility

- QualityBioLab: https://mods.factorio.com/mod/QualityBioLab
- Customizable Quality Names

Please report issues on GitHub — they are easier to track there than on the mod portal.

## Credits

- **Puzz1ebox** — original *Quality++ | Extended Qualities* author, owner, MIT license (see LICENSE)
- **Catalyss** — author of the *Quality²* fork this repository is based on
- **80xp14n7** — this fork (*Quality² + n*), made with AI assistance

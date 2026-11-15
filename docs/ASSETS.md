# 🎨 Primal: Asset Register & Licensing Attributions

All visual assets, sound effects, glyphs, and typography used in **Primal** are strictly licensed under open-source and permissive creative licenses (CC0 or CC-BY).

---

## 1. Typography

| Font Family | Author / Foundry | License | Usage |
| :--- | :--- | :--- | :--- |
| **Inter** | Rasmus Andersson | SIL Open Font License 1.1 | English numerical UI & titles |
| **Vazirmatn** | Saber Rastikerdar | SIL Open Font License 1.1 | Persian (RTL) localization |

---

## 2. Audio & Haptics

All audio assets are licensed under **Creative Commons Zero (CC0 1.0 Universal) Public Domain Dedication**. Converted and normalized to 16-bit 48kHz mono PCM lossless `.wav` files (~850 KB total bundle).

| Asset Name | Source / Author | License | Description |
| :--- | :--- | :--- | :--- |
| `shot_fire.wav` | wyzowl/sfx-kit (`digital-blip-clear`) | CC0 1.0 Universal | Crisp projectile launch / crystal shot sound |
| `tile_divide.wav` | wyzowl/sfx-kit (`impact-deep-hard`) | CC0 1.0 Universal | Deep impact when composite tile divides a factor |
| `crystal_pop_2.wav` | wyzowl/sfx-kit (`tone-step-1`) | CC0 1.0 Universal | Resonant acoustic pop for Prime 2 (C4 fundamental) |
| `crystal_pop_3.wav` | wyzowl/sfx-kit (`tone-step-2`) | CC0 1.0 Universal | Resonant acoustic pop for Prime 3 (E4 fundamental) |
| `crystal_pop_5.wav` | wyzowl/sfx-kit (`tone-step-3`) | CC0 1.0 Universal | Resonant acoustic pop for Prime 5 (G4 fundamental) |
| `crystal_pop_7.wav` | wyzowl/sfx-kit (`tone-step-4`) | CC0 1.0 Universal | Resonant acoustic pop for Prime 7 (B4 fundamental) |
| `crystal_pop_11.wav` | wyzowl/sfx-kit (`tone-step-5`) | CC0 1.0 Universal | High acoustic pop for Prime 11+ (C5 fundamental) |
| `chord_wave.wav` | wyzowl/sfx-kit (`notification-success-chime`) | CC0 1.0 Universal | Multi-prime cascade chord wave resonance |
| `soft_thunk.wav` | wyzowl/sfx-kit (`notification-failure-thud`) | CC0 1.0 Universal | Muted tactile feedback for invalid or empty target |
| `victory.wav` | wyzowl/sfx-kit (`notification-success-fanfare`) | CC0 1.0 Universal | Melodic victory fanfare upon clearing stage board |
| `game_over.wav` | wyzowl/sfx-kit (`notification-failure-minor`) | CC0 1.0 Universal | Gentle descending minor tone on out-of-shots loss |
| `ui_click.wav` | wyzowl/sfx-kit (`click-button-firm`) | CC0 1.0 Universal | Snappy tactile feedback on UI button taps |
| `fever_overdrive.wav` | wyzowl/sfx-kit (`digital-power-up`) | CC0 1.0 Universal | Powerup surge when Neon Fever Overdrive triggers |
| `pity_assist.wav` | wyzowl/sfx-kit (`notification-alert-clear`) | CC0 1.0 Universal | Clear alert bell when Sawtooth Pity Assist grants ammo/hint |
| `star_reward.wav` | wyzowl/sfx-kit (`notification-success-sparkle`) | CC0 1.0 Universal | Shimmering reward chime when claiming stars or Codex |

---

## 3. Geometric Glyphs & Prime Palette

- **Palette**: Colorblind-safe Bang Wong / Tol palette with high-contrast hue separation.
- **Prime Glyphs**: Custom geometric SVG path shapes (Circle, Triangle, Square, Pentagon, Hexagon, Star, Diamond, Octagon) mapped deterministically to prime indices $p_0 \dots p_k$ so color is never the sole differentiator.

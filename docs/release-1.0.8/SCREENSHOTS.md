# Atcha HS 1.0.8 — Play screenshot list

Phone, portrait, 1080×1920 or 1080×2400 (min 2, up to 8). Take them from the
signed release build on the emulator or device **with the seeded demo couple**
(not Selman's and Hilal's real data). Both themes exist; pick bordo (dark) for
the main set and re-shoot the same order in güneş for a light set if you want
two sets. Text overlays are optional; if used, keep the app's own words
(`docs/terminology.md`).

| # | Screen | What to show | Do not show |
|---|---|---|---|
| 1 | Bugün | The day's cards with the connected-moment art, answered state | personal photos |
| 2 | Cevap / reveal | Both answers side by side after the reveal | any real names beyond the demo couple |
| 3 | Biz | Day count, week card, "since" line | |
| 4 | Haftanın oyunu | The weekly game entry with its Gemini art | |
| 5 | Düello | Topic picker with the new film/series topics and art | |
| 6 | Bizim yılımız | The year page (preview is hidden except 20 Dec–15 Jan; use a build with the date switched or skip) | |
| 7 | Zaman kapsülü | Writing a capsule (lock date picker, 1 photo) | |
| 8 | Atcha+ | The plus page: plus rows + free card | prices (they come from the store and vary) |

Never in screenshots (store rule carried over from 1.0.2): the intimacy pack
or any flirty/"spicy" card; guilt, urgency or relationship-advice claims;
percentages or compatibility scores.

Capture on the emulator:

```bash
adb exec-out screencap -p > bugun.png
```

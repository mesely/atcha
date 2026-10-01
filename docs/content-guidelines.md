# Content guidelines

Source of truth: `supabase/seed.sql`. It is idempotent (every row is upserted by id) and ends with a check block that aborts the seed if coverage breaks.

## Voice

- Turkish first. English is a companion translation. If a line only works in English, cut it.
- Warm, playful, calm. Young but not childish, like a thoughtful friend asking over coffee.
- No therapy-speak, no pseudo-psychology, no diagnosing, no scoring the relationship.
- Never judge. Red/green flag items describe a behavior to debate playfully, never the partner ("Bulaşıkları sabaha bırakmak.").
- Inclusive. Say "partnerin". Don't assume a gender, marriage, kids, living together or a city. Wedding prompts stay hypothetical ("Bir düğün planlasan…").
- Turkish life without caricature: bayram, kombi, semt pazarı, hesabı kim öder.
- No real venues, brands or businesses.

## Register labels (`tone`)

| tone | Eyebrow | Use for |
|---|---|---|
| `light` | HAFİF | fun, everyday, nostalgic |
| `deep` | DERİN | values, conflict, family, money; prompts that need a pause |
| `flirty` | FLÖRTÖZ | tasteful, never explicit; served only after both partners opt in |

A question's tone may differ from its pack's tone.

## Formats by game

| Game | Format |
|---|---|
| `predict`, `guess` | `choice` (2–4), `scale` (1–5 with `scale_labels` min/max), or `text` |
| `would_you_rather`, `this_or_that` | `binary`, options `a` and `b` |
| `red_green` | `binary`, options `red` and `green` |
| `who_more` | `who`, `options` null, starts with "Hangimiz…" |
| `what_would_you_do` | `choice` (3–4), ends with "Ne yaparsın?" |

Predict prompts address the answerer in the second person and must work from both sides. Never use names.

## Adding content

- **Ids:** `<game>_<pack>_NN`, where game is one of `pr`, `wyr`, `tot`, `who`, `rg`, `wwyd`, `gs`. Daily questions use `d_NNN`; date ideas use `di_<slug>`.
- **Daily pool:** `game_type_id` null plus a `daily_rank`. Ranks 1–14 are the onboarding run: light to medium, answerable in under a minute, never flirty.
- **New pack:** a free pack needs a full round (`round_size`) for `predict`, `would_you_rather`, `this_or_that` and `who_more`. A premium pack needs full rounds in at least two games.
- **Retire** with `is_active = false`. Never delete or reuse an id.
- Apply the seed twice, then read every new line aloud in Turkish.

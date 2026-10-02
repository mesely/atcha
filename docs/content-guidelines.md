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

- **Ids:** `<game>_<pack>_NN`, where game is one of `pr`, `wyr`, `tot`, `who`, `rg`, `wwyd`, `gs`. Daily questions use `d_NNN`; date ideas use `di_<slug>`; guides use `g_<slug>`.
- **Daily pool:** `game_type_id` null plus a `daily_rank` and a `presentation` (below). Ranks 1–14 are the onboarding run, served in rank order: light to medium, answerable in under a minute, never flirty, never a tiny challenge or a conversation. Ranks may repeat; order is rank, then id.
- **New pack:** a free pack needs a full round (`round_size`) for `predict`, `would_you_rather`, `this_or_that` and `who_more`. A premium pack needs full rounds in at least two games.
- **Retire** with `is_active = false`. Never delete or reuse an id.
- Apply the seed twice, then read every new line aloud in Turkish.

## Daily formats (`presentation`)

Today rotates the format by weekday once the onboarding run is done: Mon check-in, Tue question, Wed would-you-rather, Thu prediction, Fri tiny challenge, Sat memory prompt, Sun conversation. Each format needs at least 8 free, non-flirty items (seed check), more is better: a small pool repeats sooner.

| presentation | Format | Write it as |
|---|---|---|
| `question` | any | The classic open question. An optional guess is offered after answering. |
| `prediction` | `choice` (best), `scale`, `text` | Second person, about the answerer, works from both sides ("Stresli bir günün sonunda en çok neye ihtiyaç duyarsın?"). Each answers for themselves, then guesses the partner. Prefer choice/scale: they score without judging. |
| `would_you_rather` | `binary` (`a`/`b`) | One line that frames the choice, two short options. Light, a little silly, no trick questions. |
| `check_in` | `scale` with min/max labels | How are you, right now or this week. Labels are feelings, not grades ("Pil bitti" … "Tam şarj"). Never guilt ("Bu hafta bana yeterince vakit ayırdın mı?" is out). |
| `memory_prompt` | `text` | A specific memory, small enough to write in a minute. Never assume a shared history the couple may not have (no "geçen yıl bu zaman"). |
| `tiny_challenge` | `text` | "Bugün …" + one small thing to do together + "Sonra yaz: …" for a one-line reflection both reveal. Must work in person **and** apart (call, message, photo): long-distance couples get them too. Served only once a partner has joined. |
| `conversation` | `text` | A slower question meant to be talked through. `deep` tone, no yes/no. |

**Follow-ups** (`follow_up` {tr, en}): an optional "talk about it" line for deep questions, shown only after both answered. One short question that continues the conversation; never a judgement, never "doğru cevap" ("Bu üç şey zamanla değişti mi?", not "Bunlarda anlaşıyor musunuz?").

## Guides ("Rehberler")

Editorial activities, 5–15 minutes, 3–7 steps, 1–4 of them `answer` steps. Not worksheets: they read like a friend suggesting a nice way to spend ten minutes.

- **Step kinds.** `read` (a few sentences that set the frame), `together` (do or say this together; nothing is stored; `timer_seconds` for a timed exercise), `answer` (a private answer, revealed when both answered; text, choice, binary or scale).
- **Shape.** Usually: a frame (read) → a private answer or two → something said out loud together → a closing answer or a small promise. End on something warm or practical, never on the hardest question.
- **Voice.** "Siz" for the couple's shared instructions ("Sırayla anlatın"), "sen" in answer prompts ("Bu hafta partnerin için yapacağın küçük şey ne?"). No therapy terms, no theories by name, no diagnosis. Repair guides say when to open them ("ikiniz de sakinleştiğinizde") and never assign blame.
- **Inclusive.** Don't assume living together, marriage, kids or a city; long-distance must be possible unless the guide is explicitly about being together (and then say so in the intro).
- **Metadata.** `category` (conversation, appreciation, communication, trust, repair, ritual), `pack_id` (the theme it belongs to), `minutes`, `tone`, `is_premium`, `art`. `intro` is the public teaser on a locked card, so it must sell the guide without giving the steps away.
- **Free vs premium.** At least five free guides, across categories, so a free couple meets the format properly.

## Date ideas

Every idea has `tags` from the fixed facet set, a `budget` (0 free · 1 low · 2 mid), an `art` key and `minutes` (a rough duration; an overnight idea can say 960). Describe an activity, never a venue, brand or business; "bir sahaf", "şehre yakın bir patika", not a name. Long-distance ideas carry `uzak_mesafe` and must work over a call.

## Art keys

Packs, guides and date ideas carry an `art` key the app maps to an illustration. Only the shared vocabulary is accepted (`is_art_key()`): `coffee, tea, breakfast, cooking, pizza, dessert, wine, picnic, sunset, stars, moon, beach, mountain, forest, bike, walk, train, car, map, museum, theatre, film, music, dance, book, letter, camera, plant, candle, boardgame, puzzle, sport, bath, videocall, gift, balloon, sparkles, home, tent, flower, palette, market`. Pick the object the activity is about, not a mood.

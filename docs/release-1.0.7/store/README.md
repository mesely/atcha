# Atcha HS 1.0.7 — store listings (seven languages)

Source of truth for the Google Play and App Store listings of 1.0.7. One JSON
file per language: `tr.json` (primary, tr-TR), `en.json` (en-US), `es.json`
(es-419; usable for es-ES and es-US), `pt-BR.json`, `de.json`, `fr.json`,
`uk.json`.

| Field | Store | Limit |
|---|---|---|
| `title` | both | 30 |
| `subtitle` | App Store | 30 |
| `short_description` | Google Play | 80 |
| `keywords` | App Store (comma-separated, no spaces) | 100 |
| `promotional_text` | App Store | 170 |
| `full_description` | both | 4000 |
| `whats_new` | both ("What's new" for 1.0.7) | 500 |
| `key_value` | internal: the one-line promise | — |

`python3 tool/v107/store_check.py` checks every limit and rejects claims the
listings never make (science, therapy outside the closing disclaimer,
percentages, compatibility scores, expert approval, AI).

Rules carried over from 1.0.2 (`docs/release-1.0.2/store/listing-tr.md`):
no guilt or urgency, no keyword stuffing, flirty content never in
screenshots. Game, tab and section names match the app's own strings in
each language (`docs/terminology.md`). Nothing here is published by the
build; uploading the listings and screenshots is a manual store step.

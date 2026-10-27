# Atcha 1.1 — research phase (documentation only)

**Status: implemented in 1.1.0 (build 42).** This folder started as the research and planning set; the implementation, its status per item and the measured results are in [`ATCHA_1.1_IMPLEMENTATION_REPORT.md`](ATCHA_1.1_IMPLEMENTATION_REPORT.md) and [`ATCHA_1.1_CHANGE_INVENTORY.md`](ATCHA_1.1_CHANGE_INVENTORY.md). The documents below are the plan as approved.

Date: 26 October 2026 · Repository at the time: branch `claude/atcha-1.0.8`, HEAD `8d30c13` (build 1.0.9+41).

## Owner review decisions (26 Oct 2026) — binding; these supersede the text

The product owner reviewed the 1.1 research on 26 October 2026. Five decisions; every document here was edited to match (full text: [`ATCHA_1.1_DEEP_RESEARCH.md`](ATCHA_1.1_DEEP_RESEARCH.md) §0).

1. **No KADES and no crisis-resource cards** (no 112 / ALO 183 / ŞÖNİM cards, no "Resource card" component, no "Hızlı çık" in the monthly flow).
2. **A4 removed** (safety surface and private route; the on-device private note, module M6).
3. **A5 removed** (screen lock, app-switcher blur).
4. **Atcha never commands.** No "phones down", no rules, no timers, no pause rule; every user-facing phrase is an invitation (*… ister misiniz?*, *isterseniz*, *bir an bulabilirsiniz*). The monthly conversation step is an open invitation to talk; success = both tap **Yaptık** after talking.
5. **Added design decisions.** (a) Hilo & Selo (hand-made wood-and-yarn puppets, flat chroma-key backgrounds) on every suitable screen — topics, Keşfet, Konuş, games, list rows, results, empty states, the tab bar — with hugging and kissing scenes and at least 1.0.9's asset volume (24 love scenes + 32 medallions + 2 portraits). (b) An original asset system: no Material, Phosphor or Fluent Emoji icons or objects, no stock or Flutter-ready packs, nothing that feels AI-generated; thread-line icons and paper-cut objects. (c) The visual direction **"Atölye"**: wine felt canvas, cream paper cards, stitched dashed borders, washi tape, paper-cut shadows, hue-coded tabs (saffron = Bugün, çini/teal = Keşfet, rose = Konuş, kraft = Geçmiş, nar = Biz); its scorecards are honest predictions from mock-ups, not measurements.

| | What |
|---|---|
| **Removed** | KADES; crisis-resource cards; A4 (and M6 Private note); A5; "phones down", the pause rule, timers |
| **Changed** | the monthly conversation step (open invitation); must-add five → three (A1–A3); G1 no longer coupled to A4; question bank 117 / 39 → 112 / 37; characters policy "scarce" → "on every suitable screen" |
| **Added** | Hilo & Selo on every suitable screen; an original asset system; Atölye |

Details: [`ATCHA_1.1_CHANGE_INVENTORY.md`](ATCHA_1.1_CHANGE_INVENTORY.md) · [`ATCHA_1.1_ASSET_SYSTEM.md`](ATCHA_1.1_ASSET_SYSTEM.md) · design board [`design-v2/ATCHA_1.1_DESIGN_BOARD.html`](design-v2/ATCHA_1.1_DESIGN_BOARD.html).

## Read first

| File | What it is |
|---|---|
| [`ATCHA_1.1_DEEP_RESEARCH.md`](ATCHA_1.1_DEEP_RESEARCH.md) | **The canonical master document** (§0 owner review decisions, then 47 sections: executive verdict → final strategic verdict). Reading order for a busy reader: §0 → §1 → §21–§24 → §36–§39 → §42–§44 → §46–§47. |

## Supporting documents

| File | What it is |
|---|---|
| [`ATCHA_1.1_QUESTION_BANK.md`](ATCHA_1.1_QUESTION_BANK.md) | 112 candidate monthly-review items (117 before the owner review removed the private-safety items), a curated canonical pool of 37 with per-item metadata and /100 scores, and one complete fifth-month example. |
| [`ATCHA_1.1_RECOMMENDATION_SYSTEM.md`](ATCHA_1.1_RECOMMENDATION_SYSTEM.md) | Architecture proposal for a consented, explainable, rule-based hybrid (options compared, features, cold start, evaluation). |
| [`ATCHA_1.1_DESIGN_STRATEGY.md`](ATCHA_1.1_DESIGN_STRATEGY.md) | Design strategy long form: tokens, component spec for the monthly flow, micro-copy catalogue, brand and characters. |
| [`ATCHA_1.1_CHANGE_INVENTORY.md`](ATCHA_1.1_CHANGE_INVENTORY.md) | What the 26 Oct 2026 owner review removed, changed and added, file by file. |
| [`ATCHA_1.1_ASSET_SYSTEM.md`](ATCHA_1.1_ASSET_SYSTEM.md) | The original asset system: Hilo & Selo scenes, thread-line icons, paper-cut objects; what is not allowed. |
| [`design-v2/`](design-v2/) | The Atölye design board ([`ATCHA_1.1_DESIGN_BOARD.html`](design-v2/ATCHA_1.1_DESIGN_BOARD.html)) and its assets (avatars, icons, objects). *(Scorecards on it are predictions from mock-ups, not measurements. The board imports its images from `design-v2/avatars/`; open it through a local web server so fonts resolve.)* |
| [`ATCHA_1.1_REFERENCES.md`](ATCHA_1.1_REFERENCES.md) | 612 DOIs from the research passes, each resolved in Crossref on 26 Oct 2026 (identity check, not a claim check). |
| [`concepts/ATCHA_1.1_CONCEPT_BOARD.html`](concepts/ATCHA_1.1_CONCEPT_BOARD.html) | Static HTML concept mock-ups (Kartpostal, Biz deck, Keşfet slate, "Neden bu?", Küçük jest, reveal; the safety section was removed after the owner review). Every block is labelled **CONCEPT — NOT IMPLEMENTED**. Open it in a browser. |
| [`research-notes/`](research-notes/) | The working notes of the seven research passes (science core; attachment and measures; Turkish context; Turkish Gen Z; competitors; gameful design and retention; recommenders, privacy and analytics) plus the code inventory, the digest of earlier research and the Paired screen inventory. **Working material:** wording may be looser than the master document, which supersedes them. |

## Figma

New research file (concepts only; no production design source was opened or changed): <https://www.figma.com/design/GJpakTgk3p1Q7kDGqDkJrs>. It holds the **monthly-review flow (frames M1–M11)**; the rest of the requested structure could not be built on the Starter plan (three pages and a tool-call cap) and is specified in the master document §41 and in the concept board.

## What was and was not done

- **Changed:** only files under `docs/release-1.1/` (including the documentation-only edits that applied the 26 Oct 2026 owner review).
- **Not touched:** application code, Flutter, backend, migrations, production data, deployments, notifications, existing UI components.
- **Production data** was read **only** through read-only aggregate queries (counts and seed content; no private answers).
- **No expert, lawyer or clinician reviewed anything.** Legal and safety statements are a non-lawyer's reading of public text and are flagged for review (master §33, §44).
- **No user research was done.** The only usage evidence is one couple, one of whom builds the app.

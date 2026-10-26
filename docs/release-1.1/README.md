# Atcha 1.1 — research phase (documentation only)

**Status: research and planning. Nothing here is implemented, deployed or wired into the app.** Implementation waits for product-manager review.

Date: 26 October 2026 · Repository at the time: branch `claude/atcha-1.0.8`, HEAD `8d30c13` (build 1.0.9+41).

## Read first

| File | What it is |
|---|---|
| [`ATCHA_1.1_DEEP_RESEARCH.md`](ATCHA_1.1_DEEP_RESEARCH.md) | **The canonical master document** (47 sections: executive verdict → final strategic verdict). Reading order for a busy reader: §1 → §21–§24 → §36–§39 → §42–§44 → §46–§47. |

## Supporting documents

| File | What it is |
|---|---|
| [`ATCHA_1.1_QUESTION_BANK.md`](ATCHA_1.1_QUESTION_BANK.md) | 117 candidate monthly-review items, a curated canonical pool of 39 with per-item metadata and /100 scores, and one complete fifth-month example. |
| [`ATCHA_1.1_RECOMMENDATION_SYSTEM.md`](ATCHA_1.1_RECOMMENDATION_SYSTEM.md) | Architecture proposal for a consented, explainable, rule-based hybrid (options compared, features, cold start, evaluation). |
| [`ATCHA_1.1_DESIGN_STRATEGY.md`](ATCHA_1.1_DESIGN_STRATEGY.md) | Design strategy long form: tokens, component spec for the monthly flow, micro-copy catalogue, brand and characters. |
| [`ATCHA_1.1_REFERENCES.md`](ATCHA_1.1_REFERENCES.md) | 612 DOIs from the research passes, each resolved in Crossref on 26 Oct 2026 (identity check, not a claim check). |
| [`concepts/ATCHA_1.1_CONCEPT_BOARD.html`](concepts/ATCHA_1.1_CONCEPT_BOARD.html) | Static HTML concept mock-ups (Kartpostal, Biz deck, Keşfet slate, "Neden bu?", Küçük jest, safety, reveal). Every block is labelled **CONCEPT — NOT IMPLEMENTED**. Open it in a browser. |
| [`research-notes/`](research-notes/) | The working notes of the seven research passes (science core; attachment and measures; Turkish context; Turkish Gen Z; competitors; gameful design and retention; recommenders, privacy and analytics) plus the code inventory, the digest of earlier research and the Paired screen inventory. **Working material:** wording may be looser than the master document, which supersedes them. |

## Figma

New research file (concepts only; no production design source was opened or changed): <https://www.figma.com/design/GJpakTgk3p1Q7kDGqDkJrs>. It holds the **monthly-review flow (frames M1–M11)**; the rest of the requested structure could not be built on the Starter plan (three pages and a tool-call cap) and is specified in the master document §41 and in the concept board.

## What was and was not done

- **Changed:** only files under `docs/release-1.1/`.
- **Not touched:** application code, Flutter, backend, migrations, production data, deployments, notifications, existing UI components.
- **Production data** was read **only** through read-only aggregate queries (counts and seed content; no private answers).
- **No expert, lawyer or clinician reviewed anything.** Legal and safety statements are a non-lawyer's reading of public text and are flagged for review (master §33, §44).
- **No user research was done.** The only usage evidence is one couple, one of whom builds the app.

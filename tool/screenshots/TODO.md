# Screenshot harness: states not coverable yet

States the brief asks for that the current app (before the wave-2 redesign)
does not have. Add a `shot(...)` for each as soon as the surface exists, and
delete its line here.

## Missing screens or UI

| Surface | State | Why it is missing | Proxy shot today |
|---|---|---|---|
| auth | Welcome story carousel | Welcome is one screen with two buttons | `auth/welcome` |
| memories | Photo viewer (full screen, swipe, pinch) | No viewer: tapping a photo in the detail does nothing | `memories/detail` |
| memories | Memories gallery and its empty state | No memories list; memories appear only as Biz timeline rows | `us/new_couple`, `us/rich_timeline` |
| settings | "Partner left" message | When the partner unlinks, the app silently returns to solo | `settings/partner_left` (solo settings) |
| settings | Profile header with avatars, avatar upload | Not built (backend and storage policy exist) | `settings/main` |
| today | Talk prompt and "save" after the reveal | Not built (`saved_items` does not exist) | `today/reacted_with_note` |
| today | Supporting modules (game turn waiting, upcoming date, on this day, guide) | Not built | none |
| today | Per-format daily heroes (would-you-rather, check-in, prediction, memory prompt) | Needs the backend `presentation` kind; today every daily item renders the same card | `answer/compose_*` |
| play | Theme / pack browser | Packs are listed only inside a game | `play/game_predict_free_full` |
| play | Distinct round UI per family (WYR split, this-or-that swipe, who-more avatars, flags) | Every family uses the same composer | `rounds/<family>_answer` (all seven render, but look alike) |
| play | Per-item reactions in results; card-by-card reveal deck | Results are one list | `rounds/<family>_results_full` |
| play | Guides (conversations, appreciation, repair, rituals) | New feature, not built | none |
| us | Saved answers shelf; memories gallery block; insight visuals | Not built | `us/rich_full` |
| global | Illustrated empty states | Empty states are text only | `global/empty_*` |
| global | Custom questions ("Kendi sorunu sor") | Stretch feature, not built | none |

## Coverable later with more fake support

| State | What it needs |
|---|---|
| Notification preferences failing to load | `FakeSettingsRepository` fetch failure (the fake only fails writes) |
| Paywall while store products load | a gate on `FakeStoreGateway.products` |
| Onboarding name save failing | `FakeOnboardingRepository.failSave` shot (supported; not yet declared) |
| Text composer with the keyboard up | a fake keyboard inset (`viewInsets`) and a drawn keyboard; Flutter tests cannot render the system keyboard |

## Findings from the first full run (pre-redesign app)

- Memory editor, latent race: when a save finishes before the next frame
  (instant fakes), `_save`'s `maybePop` meets the `PopScope` of the last
  build (`dirty`, not `saving`) and the "Değişiklikler silinsin mi?" dialog
  appears over the success toast. With real network latency a `saving`
  frame is built first and the pop goes through, so users should not see
  it; `global/toast_memory_saved` holds the save across frames for that
  reason. A sturdier editor would clear `dirty` (or pop with
  `Navigator.pop`) after a successful save.

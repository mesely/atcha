# Atcha motion (1.1)

Atcha should feel **alive, not busy**. Motion exists to show **cause and effect, hierarchy, continuity, a change of state, the other person, and one emotional payoff**; never to decorate. The characters do not bob; one excellent transition beats perpetual movement.

Tokens live in `lib/design/motion.dart` (`AtchaMotion`, `AtchaHaptics`, `AtchaAnimate`). Read them through `AtchaMotion.of(context)` so reduced motion is honoured: crossfades only, ≤ 120 ms, no translation, no scale, nothing perpetual. Critical information never depends on an animation.

## Duration classes

| Class | Token | ms | Used for |
|---|---|---:|---|
| Instant feedback | `durationInstant` | 90 | a press, a toggle, a reaction landing |
| Small transition | `durationSmall` | 160 | a chip, a progress dot settling, a count, an unread dot |
| Standard transition | `durationStandard` | 260 | tab change, a section opening or closing, a list entering |
| Major reveal | `durationMajor` | 520 | both answers opening, the monthly seal, a memento arriving |

## Easing classes

| Class | Token | Curve | Used for |
|---|---|---|---|
| Functional | `curveFunctional` | emphasized `(0.2, 0, 0, 1)` | things that respond: press, selection, a progress line filling |
| Expressive | `curveExpressive` | spring (`snap`) | things that land with a little life: a reaction, a seal |
| Shared / reveal | `curveShared` | emphasized decelerate | things that arrive, and things two people share: the reveal, a card entering |

## Priority moments

| Moment | Motion | Haptic |
|---|---|---|
| Tab change | cross-fade + 8 pt rise of the new page (standard, functional) | selection |
| Section / card expansion | height + fade (standard, functional) | none |
| **Daily progress** | the line extends and the dot settles with a small spring; no confetti; the full-day state warms the line once | light |
| Answer selection | the chosen option snaps (expressive), the others dim | selection |
| Answer sealed | the answer softens and folds (`atchaSeal`, major) | light |
| Partner answered | one soft pulse on the partner's dot, then rest | none |
| **Mutual reveal** | two quotes enter with a 40 ms stagger (shared, major) | success |
| Result comparison | the two sides settle into place (standard, shared) | none |
| Reaction | the emoji pops in (`atchaPop`) beside the bubble, bubble width never changes | selection |
| Message send | the bubble slides up from the composer (small, functional) | light |
| Unread → read | the unread dot shrinks away (small) | none |
| **Monthly Review progress** | the path fills to the next marker (standard, functional) | selection |
| Monthly seal / memento | the seal presses into the card (major, expressive) | success |
| Journey progression | the step marker fills, the next opens (standard) | selection |

## Rules

1. One motion per change. Never two things animating for the same reason.
2. Entrances once, not on every rebuild. Loops only for waiting states, slow (`atchaBreathe`), and never on characters.
3. Scroll-driven motion uses transform and opacity only, one `AnimatedBuilder` per figure, inside a `RepaintBoundary`.
4. Under 300 ms unless it is a ceremony (reveal, seal, memento).
5. Never animate layout of large lists; never block input.
6. A test pumps a settled state: nothing animates forever except `atchaBreathe` and `atchaShimmer`.

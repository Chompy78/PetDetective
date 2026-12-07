# Decision briefs for John

Source: `docs/TASK_BOARD.md`, `AGENTS.md`, `DECISIONS.md`, `CHANGELOG.md`, `docs/sweep-log.md`. Nothing here is a new fact. Where a file is silent, it says [VERIFY].

| Task | Options | Recommended |
|---|---|---|
| Seasonal events | 3 | None (need trigger choice) |
| Pet show competitions | 3 | None (need format) |
| Witness relationship system | 3 | 1 |
| Legendary case chains | 3 | None (need structure) |
| Decorative paw-print hint trail | 3 | None (need strength) |
| Ambient background music toggle | 2 | None (need track) |
| Case expiration / real stakes | 3 | 2 |
| Streak-based reputation multiplier | 3 | None (need curve) |
| Add a LICENSE file | 3 | None (need licence) |
| Move save data to IndexedDB | 2 | 2 |
| Custom GitHub Pages domain | 2 | 2 |
| Parent dashboard view | 2 | 2 |
| Localization/i18n scaffold | 2 | 2 |

## Open decisions

### Seasonal events
- Question: How should a season be switched on: by the real calendar date, a manual toggle, or at random?
- Why it is stuck: The board says there is a "genuine trade-off on trigger mechanism (real calendar date vs. manual toggle vs. random) that a human should decide before building".
- Options:
  1. Real calendar date. Seasons turn on by themselves. Effort is high and risk medium for the whole task. The extra cost of this trigger is [VERIFY: not in the files].
  2. Manual toggle. A chosen season is switched on by hand. Same task effort and risk. Extra cost [VERIFY].
  3. Random. Same task effort and risk. Extra cost [VERIFY].
- Recommendation: The files do not give enough to recommend. John needs to supply one fact: which trigger he wants.
- If John picks it: Record the choice, then build the seasonal variants gated behind that trigger, leaving the non-seasonal path unchanged.

### Pet show competitions
- Question: What format should the pet show competition take?
- Why it is stuck: The board says the "rules/format [are] genuinely undecided (a human should pick the game shape here)".
- Options:
  1. John names a format now. The board lists no candidate formats [VERIFY: John supplies one]. Task effort is high and risk medium.
  2. Leave it in LATER until a format is chosen. No cost, and it stays blocked.
  3. Move it to ON HOLD. The board says ON HOLD work is not picked up automatically. No cost.
- Recommendation: The files do not give enough to recommend. John needs to supply one fact: the competition format.
- If John picks it: Record the format, then build a first playable version in a new tab that reuses `state.rescued` and does not touch the case-solving flow.

### Witness relationship system
- Question: What clue-quality bonus should recurring owners give?
- Why it is stuck: The board says "the exact clue-quality effect is a design call worth confirming", and the first attempt was "Attempted and parked (2026-07-17 sweep)".
- Options:
  1. Quality-only bonus. Reliably tag a real clue 'fresh', or reduce clue noise, and never reveal an exact clickable location. This is the fix the board itself describes. Task effort is medium-high, risk medium.
  2. Extra clue on each investigate, as in the board's original plan. The board warns any exact, deterministic reveal lets a player reach a near-free solve. The board ties that problem to `nextDay()` being free. Since then, a daily search limit and running costs were added (CHANGELOG, 2026-10-28). Whether that fixes it is [VERIFY: not tested in the files].
  3. Leave it parked. No cost, and no owner relationship feature.
- Recommendation: Option 1. It is the approach the board says is needed. The `defaultState` bug the board said must land first is now fixed (CHANGELOG, 2026-10-28).
- If John picks it: Build option 1 with `state.ownerAffinity` and show affinity in the Agency tab or owner blurb. This adds a save field, so check whether the save key needs a bump.

### Legendary case chains
- Question: Should a legendary chain be a fixed script or built procedurally, and how does it fit with `choosePet()` and `newCase()`?
- Why it is stuck: The board says "chain structure/state shape is a genuine architectural decision, not a small tweak."
- Options:
  1. Fixed script. The board names it but gives no cost for it. Task effort is high, risk medium-high.
  2. Procedural chain. Same task effort and risk. Extra cost [VERIFY].
  3. Leave it in LATER. No cost, and the biggest addition on the board stays unbuilt.
- Recommendation: The files do not give enough to recommend. John needs to supply one fact: fixed script or procedural.
- If John picks it: Record the choice, then model the chain as an ordered list of sub-cases in one save record. Bump the save key if the shape is incompatible (it is `...-save-v2` now).

### Decorative paw-print hint trail
- Question: How strong should the visual hint trail be?
- Why it is stuck: The board says "a human should confirm how subtle to keep it before building", because it "could make the game too easy if too legible".
- Options:
  1. Faint trail only after 2+ 'fresh' clues point the same direction. This is the board's own plan. Task effort is medium, risk medium.
  2. A stronger trail. Easier game, per the board's warning. Extra cost [VERIFY].
  3. Do not build it. No cost.
- Recommendation: The files do not give enough to recommend. John needs to supply one fact: how strong a hint he wants.
- If John picks it: Record the strength, then add the CSS trail under that condition.

### Ambient background music toggle
- Question: Which music track should the game use, if any?
- Why it is stuck: The board says the task "needs a real audio loop asset" and "a human should pick/approve the track first".
- Options:
  1. John picks and approves a licensed loop. The cost of the asset or licence is [VERIFY: not in the files]. Task effort is medium, risk medium.
  2. Leave it on hold. No cost, and the game keeps its synthesised sound effects only.
- Recommendation: The files do not give enough to recommend. John needs to supply one fact: which track, and under what licence.
- If John picks it: Add a `state.musicOn` toggle with a looping audio element, default off.

### Case expiration / real stakes
- Question: Should cases be able to fail?
- Why it is stuck: The board says it "conflicts with the game's own stated 'no timers' design pillar; a human should decide whether this is even wanted".
- Options:
  1. Build it with a day cap (the board's example is day 8) and a gentle "case lost" outcome. Task effort is medium, risk medium.
  2. Do not build it. No cost.
  3. Keep it on hold. No cost.
- Recommendation: Option 2. The board says it conflicts with a design pillar. `DECISIONS.md` (2026-10-28) chose the daily search limit "without adding a failure state".
- If John picks it: Option 2 means remove the task from the board. Option 1 means add the day cap and a non-punitive outcome.

### Streak-based reputation multiplier
- Question: What should the multiplier curve be?
- Why it is stuck: The board says it is "easy to unbalance without playtesting; a human should sanity-check the multiplier curve first".
- Options:
  1. Approve the board's example: +10% per consecutive solve, capped at +50%. Task effort is medium, risk medium.
  2. A different curve. John supplies it [VERIFY].
  3. Do not build it. No cost.
- Recommendation: The files do not give enough to recommend, as they hold no playtest data. John needs to supply one fact: the curve he wants.
- If John picks it: Apply the multiplier in the solve branch of `investigate()` and reset it when a case is abandoned.

### Add a LICENSE file
- Question: Which licence, if any, should the project use?
- Why it is stuck: The board says "license choice is a human decision".
- Options:
  1. An open-source licence. Which one is [VERIFY].
  2. "All rights reserved" or private. The board lists this as possible.
  3. No LICENSE file. No cost.
- Recommendation: The files do not give enough to recommend. John needs to supply one fact: the licence he intends.
- If John picks it: Add the matching `LICENSE` file (effort is low).

### Move save data to IndexedDB
- Question: Is `localStorage` actually running out of room?
- Why it is stuck: The board says to "confirm there's an actual localStorage limitation being hit before starting".
- Options:
  1. Approve the move. Task effort is high and risk is high, because it touches the only persistence layer.
  2. Stay on `localStorage`. No cost.
- Recommendation: Option 2. The board says it is "only worth doing if a real limit is actually hit", and no file records one.
- If John picks it: Option 1 means design a migration from the existing save blob, keeping export and import working.

### Custom GitHub Pages domain
- Question: Is there a domain to use?
- Why it is stuck: The board says "is there a domain to use (flag before building — this has a real-world cost)".
- Options:
  1. Use a domain John owns. The cost is [VERIFY: no figure in the files]. Task effort is low.
  2. Keep the default Pages address. No cost.
- Recommendation: Option 2, unless John already has a domain. The board says it needs "a human-owned domain" and none is named in the files.
- If John picks it: Option 1 means set the domain in Pages settings and add a `CNAME` file.

### Parent dashboard view
- Question: Is a parent dashboard in scope?
- Why it is stuck: The board says it "needs a human decision on whether it's wanted at all", and calls it "real scope growth for a project meant to stay simple".
- Options:
  1. Approve it. Task effort is high, risk medium. What it would show is [VERIFY: no spec in the files].
  2. Decline it. No cost.
- Recommendation: Option 2. The board itself says it grows scope for a project meant to stay simple.
- If John picks it: Option 2 means remove the task from the board. Option 1 means write a spec first.

### Localization/i18n scaffold
- Question: Is another language actually planned?
- Why it is stuck: The board says "Premature unless another language is actually planned" and asks "is another language actually planned (flag before building)".
- Options:
  1. Name a target language and approve it. Task effort is high, risk medium.
  2. Decline for now. No cost.
- Recommendation: Option 2. No file names a planned language.
- If John picks it: Option 1 means record the language, then build the scaffold.

## Left out on purpose

- "Real multi-case capacity" and "Real cost on wrong-location searches" are marked "Human decision needed first" on the board. They look already decided and shipped. See `DECISIONS.md` (2026-10-28 and 2026-10-29) and `CHANGELOG.md`. The board entries look out of date. I have not changed the board.
- Tasks that are waiting on running something (the emoji font check, the Godot parity work, the Lighthouse audit) are not decisions.
- "Not recommended" ideas with no decision flag (next-day confirm, adaptive difficulty, global leaderboard) are left out.

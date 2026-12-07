# Decisions

Architectural/process decisions and the *why* behind them. Format:

```
## D-<YYYY-MM-DD>-<branch-slug> — <short title>
**Context:** what prompted this decision.
**Options:** what was considered.
**Decision:** what was chosen.
**Why:** the reasoning.
**Status:** Active | Superseded by D-...
```

## D-2026-12-07-decision-briefs-round-1 — Six board decisions from AI-written decision briefs
**Context:** A home-server helper (agent queue) wrote `docs/decision-briefs.md`, one brief per open decision. John
answered "all as recommended" in chat on 7 Dec 2026. The project goal (AGENTS.md) is a game that ends up in Godot.
**Options:** as listed in each brief.
**Decision:** Witness relationship system: quality-only clue bonus. Declined and removed from the board: case
expiration (clashes with the 2026-10-28 "no failure state" choice), IndexedDB (no storage limit hit), custom domain
(none owned), parent dashboard (scope), i18n (no language planned). Left open (the briefs gave no recommendation):
seasonal events, pet shows, legendary chains, hint trail, music, streak curve, licence.
**Why:** each brief's recommendation, based on the board's own notes.
**Status:** Active

## D-2026-10-29-multi-case-personality — Per-case state, save v2, generated personality trails
**Context:** The agency text promised several active cases, and pet personality only changed flavour text. Both
needed the single global `activeCase`/`day`/`clues` replaced.
**Options:** (1) keep one case and just reword the text; (2) a `cases` list with `day`/`clues` per case and a
shared daily search budget; (3) per-case search budgets.
**Decision:** (2). `SAVE_KEY` bumped to v2; `migrateState()` (web) / `_merge_over_defaults()` (Godot) convert v1
saves and v1 save codes. Trails are generated per case: 4 distinct places, at least 2 from
`PERSONALITY_AFFINITY` (which matches `PERSONALITY_TIPS`).
**Why:** A shared budget makes taking more cases a real trade-off. Distinct stops remove the repeat-location
problems that got the earlier attempt reverted (misdated clues, "trail has moved" while it hadn't), and the
guaranteed on-personality stops keep the tips true.
**Status:** Active.

## D-2026-10-28-search-limit-upkeep — Limit searches per day and charge agency running costs
**Context:** Players could search all 12 places on day 1 for free, which made the moving trail and clue ages
pointless.
**Options:** (1) searches per day; (2) a fee per search; (3) leave it free.
**Decision:** 3 searches a day, +1 per agency level, plus a daily running cost by level ($0/10/25/50/90) charged
when Next day is pressed. Money is floored at $0 so a young player can never be locked out.
**Why:** Makes each day a choice without adding a failure state; upgrades now buy something real (more searches)
and cost something real (running costs). Level 1 (Garage) is free so a new player is never penalised.
**Status:** Active. The numbers are first guesses — retune after real play.

## D-2026-10-28-godot-port — Port the game to Godot 4 in a `godot/` folder, keep the web version
**Context:** The owner asked for the game to be finished in Godot. `AGENTS.md` listed "vanilla JS only" and
"don't change the single-file structure without discussing" as hard rules.
**Options:** (A1) add a Godot port in `godot/` and leave the PWA untouched; (A2) replace the JS app.
**Decision:** A1. Same data tables, same rules, same save keys, so a save code from one version loads in the
other. Logic (`game.gd`) is kept free of UI so it can be tested headless.
**Why:** The PWA works and is installable today; replacing it before the port is proven would throw that away.
The owner's request counts as the discussion `AGENTS.md` asks for.
**Status:** Active. `AGENTS.md` now scopes the vanilla-JS rule to the web app and describes `godot/`.

## D-2026-07-28-technical-access-not-scope — Add a "technical access ≠ scope" rule to AGENTS.md
**Context:** Direct testing on Home AI Server (a different project sharing this AI_templates standard)
confirmed a real gap: a session with broad, non-enforced filesystem/connector access (there, a Windows
app's drive mapping covering multiple projects, not a project-scoped one) reasoned it *would* edit a
different project's files if asked, since it saw no rule stopping it.
**Options:** Leave it as an unstated assumption; or state it explicitly in AGENTS.md, matching the
standard-level rule now added to AI_templates' `AGENTS_TEMPLATE.md`/`AI_RULES.md`.
**Decision:** State it explicitly.
**Why:** The Home AI Server test showed the assumption doesn't hold — a session without an enforced
technical boundary needs to actually be told, not just expected to infer it.
**Status:** Active. See AI_templates' `D-2026-07-28-technical-access-not-scope` for the full reasoning.

## D-2026-07-17-detective-theories — Escape player-entered theory text before rendering
**Context:** The detective-theories task adds the first free-text player input in the codebase (`state.
activeCase.theory`) that gets interpolated into `innerHTML` via `render()`'s `*Html()` functions — every
other dynamic string in the game is developer-authored. `AGENTS.md`'s hard rules already flag unescaped
innerHTML interpolation as a risk once player-generated text is involved.
**Options:** (1) Interpolate the raw value — rejected, since typing `<`/`>`/`&` would corrupt the
`<textarea>`'s own markup, not just a theoretical security concern; (2) escape it at render time.
**Decision:** Added an `escapeHtml()` helper and apply it to `state.activeCase.theory` wherever it's
rendered.
**Why:** Fixes a real, easily-triggered rendering bug (not just a hypothetical one) and establishes the
pattern to reuse for any future free-text player input (e.g. a custom agency name).
**Status:** Active

## D-2026-07-17-on-hold-bucket — Add an ⏸️ ON HOLD bucket to the task board
**Context:** A batch of 60 brainstormed ideas needed to be captured on `docs/TASK_BOARD.md` without being
eligible for automatic pickup by `/pick-task` or `/sweep-tasks` — most are speculative, unscoped, or
explicitly flagged as needing a human decision before they're built.
**Options:** (1) Put them in LATER and rely on Risk ratings alone — rejected, since `/pick-task` has no
risk gate at all and would still surface them; (2) a separate file outside `docs/TASK_BOARD.md` — rejected,
splits the single source of truth the skills already read; (3) a fourth board bucket (`⏸️ ON HOLD`)
excluded by explicit instruction in `/pick-task`, `/sweep-tasks`, and `/add-task`, and documented in
`AGENTS.md`.
**Decision:** Option 3 — a fourth `⏸️ ON HOLD` bucket, excluded by name in every skill that reads the board.
**Why:** Keeps one file as the single source of truth while giving a real, board-visible "parked, don't
touch" state that doesn't depend on Risk tagging alone (which `/pick-task` doesn't use as a gate at all).
**Status:** Active

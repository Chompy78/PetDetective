# Changelog

One line per shipped change, newest on top.

- 2026-12-07 — docs: decision briefs (`docs/decision-briefs.md`, written by the home-server agent queue); John took six as recommended (`D-2026-12-07-decision-briefs-round-1`). Removed as declined: case expiration, IndexedDB, custom domain, parent dashboard, i18n. AGENTS.md gained an "Ultimate goal" section.
- 2026-12-06 — docs: AGENTS.md gained an "Agent queue" section (what the home-server agent queue suits; John approved)
- 2026-11-05 — fix(web): save loading and import are stricter. A pasted code that is `{}`, a number, or has no `money` is
  rejected instead of wiping the save, a non-list `cases` no longer throws, and a corrupt v2 save falls back to the v1
  save. Service-worker cache bumped to v6. Godot: loading or importing a save now fixes a bad agency level, negative money, and drops broken cases.
- 2026-11-05 — feat(godot): cartoon art drawn in code (`godot/art.gd`): a portrait for each of the 10 pets (Notebook,
  Collection) and a badge for each of the 12 locations (Map), with emoji as fallback. No image files, no downloads. Android build 1.3.0 (code 5).
- 2026-11-05 — test/docs: `node tests/parity.js` checks that 11 game tables match between `app.js` and
  `godot/data.gd` (confirmed it fails on a deliberate mismatch); added `docs/ART-GUIDE.md` (style, prompt prefix,
  ~60-asset checklist) for later AI-made graphics. Sync task narrowed to logic only.
- 2026-10-29 — feat: multiple active cases (up to the agency level's capacity; next day moves every trail, the
  daily search budget is shared) and personality-driven trails (4 distinct stops, at least 2 the personality
  favours), in both the web app and the Godot port. Save key bumped to `...-save-v2` with automatic migration
  of v1 saves and v1 save codes. Added `tests/web-logic.test.js`. Graduated the personality-movement task.
- 2026-10-28 — feat: daily search limit (3 + 1 per agency level) and agency running costs charged on each Next day
  ($0/10/25/50/90 by level, never below $0), in both the web app and the Godot port. New save field `searchesUsed`
  is additive (old saves load fine, no `SAVE_KEY` bump). Service-worker cache bumped to v4.
- 2026-10-28 — fix(godot): Next day / Accept case buttons pinned in a bar that is always on screen (they sat below the
  fold on phones); content now keeps out of camera cutouts via the display safe area. APK 1.0.1.
- 2026-10-28 — feat(godot): Android export preset (arm64, landscape, debug-signed APK) and ETC2/ASTC textures.
- 2026-10-28 — feat: Godot 4 port in `godot/` — all 10 pets, 12 places, agency, collection, HQ, notebook,
  headlines, thank-you letters, sound, save/load, web-compatible save codes, headless smoke test, web export preset.
- 2026-10-28 — fix: `defaultState` is now a `createDefaultState()` factory, so "Reset save" and import no longer
  share array/object fields with a global singleton.
- 2026-07-28 — docs: added a "Technical Access ≠ Scope" section to `AGENTS.md`, retrofitted from a new
  standard-level rule in AI_templates (`AGENTS_TEMPLATE.md`/`AI_RULES.md` Rule 10), after direct testing on
  Home AI Server confirmed a session with broad, non-enforced access would cross into a different project's
  files if asked. See `DECISIONS.md` D-2026-07-28-technical-access-not-scope.
- 2026-07-17 — feat: tap a photo chip (Collection or HQ) to view it enlarged in a lightbox; tap the
  backdrop or ✕ to close.
- 2026-07-17 — feat: `taskboard.html` — a standalone viewer that fetches and renders `docs/TASK_BOARD.md`
  live (no build step, never cached), with per-bucket filtering, search, and a collapsed-by-default
  ON HOLD section.
- 2026-07-17 — feat: Pet HQ trophy room — a new tab showcasing rescued pets by rarity, companions, and a
  photo strip.
- 2026-07-17 — feat: detective theories & predictions — a free-text notebook field, persisted per active
  case and cleared on a new case, with player input HTML-escaped before rendering.
- 2026-07-17 — feat: newspaper headlines — a rarity-scaled headline archive shown in the Collection tab
  after each solve.
- 2026-07-17 — feat: rescue thank-you letters — an in-character note from the owner in the celebration
  modal on solve.
- 2026-07-17 — docs(roadmap): add 56 parked ideas to a new ⏸️ ON HOLD bucket on the roadmap, excluded from
  `/pick-task` and `/sweep-tasks` by explicit instruction in those skills and in `AGENTS.md`.
- 2026-07-17 — docs: add AI-agent workflow scaffold (`AGENTS.md`, `.claude/` skills, roadmap/decision docs).

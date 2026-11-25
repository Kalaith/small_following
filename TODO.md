# Small Following: agent TODO

Updated 25 November 2026. Only outstanding work an agent can do alone belongs
here. Left out on purpose because they need the owner: playing the abbey by
hand and retuning the Pope from it (see the measured attempt in
`docs/RELEASE.md`), the manual release-candidate run, the release metadata
(version label and date, base currency for the $5 price, supported systems,
support contact), the SteamPipe inputs and whether Steam builds report
analytics as `steam` (`docs/RELEASE.md`), and filling `docs/STORE.md`.

Direction (owner, confirmed): the complete story through the hilltop abbey
and the Pope; a Steam release at $5; bundled audio, art and toolkit assets
are cleared for commercial use. All six areas are built.

Project constraint: do not add automated test suites or fixtures. Follow
`AGENTS.md` for parse/import and visual/runtime verification. The release
pass is the capture tour's `-- --campaign` mode.

## Open

- [ ] **Interface size setting.** There is none. The layout already follows
  the window (`ScreenFit` in `main.gd`); a size slider would set
  `content_scale_factor` through the toolkit's `Display.set_ui_scale`, saved
  in `scripts/settings_store.gd` and shown in the settings screen's Display
  section. Capture settings, HUD and ritual at the largest and smallest
  value and look.
- [ ] **Browser at a small window.** Play the web build in Chrome at about
  1280x720 (the Godot captures at that size look right; the browser was only
  played full width).
- [ ] **Credits panel sizing.** The toolkit's `ui/credits_page.gd` sizes its
  panel from the viewport once in `_ready`, so a resize while Credits is
  open keeps the old size. Fix in `../godot_toolkit` (follow `resized`).

## Rules that still hold

- Progression and preferences save separately; a purchase persists before
  it spends.
- Each map teaches one mechanic and its effects stay local to it.
- Files stay under 800 lines. See `AGENTS.md`.

# Small Following project notes

Reference moved out of `AGENTS.md`. Where the two disagree, `AGENTS.md` wins.

The project holds only the game: `project.godot`, `scenes/`, `scripts/`, `data/`, `assets/`, export presets. Tests and most docs were removed on purpose. Exception: `docs/MAP_ROADMAP.md` (map order, each map's mechanic, shared rules for new maps) — read it before planning or building a map. A new map's plan may live in `docs/` while being built; delete it once the map is in.

## Product invariants

- The player (the little robed cultist) can always move directly, including between rounds and with the ritual screen open; Tab returns to the visible village between rounds.
- The village fills most of the screen in rounds: small persistent HUD, contextual interactions. The ritual upgrade screen is a separate, deliberately large intermission.
- Robe cloth trails movement and settles at rest.
- The upgrade screen is a purple occult circle whose nodes and connections form its geometry; never a rectangular skill-card menu.
- Talking frequency, conviction per phrase and running speed stay mechanically distinct. Keep conviction overflow so upgrades improve cumulative recruitment.

## Project engineering

- **Compatibility** renderer.
- The shared toolkit `../godot_toolkit` is linked as `res://addons/hatchery/` via `..\godot_toolkit\tools\Link-Toolkit.ps1 -ProjectDir .` (a Git-ignored junction; plain preloaded GDScript, not a plugin). Used: `core/balance.gd`, JSON/data-rule helpers, key/pad bindings, settings store, `JsonSave` (progression), tap-to-walk pointer, display/audio helpers, placeholder shapes. Game policy stays in `scripts/` (`settings_store.gd`: settings, rebindable actions; `progression_save.gd`: save schema, validation, migration; `village_input.gd`: where a tap may walk), plus the settings screen and ritual styling. Change toolkit code in `../godot_toolkit` under its own AGENTS.md.
- Fonts (SIL Open Font License, texts beside them in `assets/fonts/`): Cabin (`body.tres`, semibold) is the project font, so `ThemeDB.fallback_font` is Cabin; Almendra Bold (`scripts/fonts.gd`, `DISPLAY`) is for titles and painted place names, not small text. A new font needs its licence in `Fonts.LICENCES`, which the credits page shows.
- Feet origins and Y sorting for 2D actors/props. World collision is layer 2; player is layer 1.
- What differs between areas by name, people or crowds is one row in `scripts/areas.gd`; bosses extend `scripts/boss.gd`.
- Opening settings pauses the scene tree; main and its menus keep processing, `Actors` stops.
- Donations are held in memory during a round and saved when it ends, on purchases, boss wins, travel, focus loss and exit. Saves drop inscriptions that no longer exist rather than failing.
- Movement is independent of earning, rounds, upgrade UI and automation.
- Balance in `data/balance.json`; upgrades in `data/upgrades.json` with stable ids and supported effect types. Purchase validation lives in the progression owner, never only in button state. A purchase never deducts currency if saving fails.
- **No automated checks**: write no tests, scripts, fixtures or runners, and don't restore deleted ones. Verify with the parse/import check and by running the game (`Run.ps1`).
- Analytics: the toolkit's `telemetry/signals_client.gd` (see `GODOT_TOOLKIT.md`), run by `scripts/analytics_wiring.gd` (a child of `main.gd`), sends anonymous play stats to Hatchery Signals (`apps/game_analytics`, live at `https://webhatchery.au/game_analytics`, the same endpoint for every build; the source is tagged per build). Config and the build's intake key are in `data/analytics.json` (listed in both presets' `include_filter`); the key is the one registered for `small_following` on the portal's Games page (`https://webhatchery.au/game_analytics/games`); rotating it there means rebuilding with the new key. Each round is a run: `run_started` when a round begins and `run_ended` when it stops (`finished`, `won`, or `abandoned` for the title), built by `scripts/run_report.gd` from area and upgrade ids, counts and flags only. Milestones come from the progression (`run_report.gd`), and `game_completed` when the Pope is won over in play. It is off headless, under any tools/ script (the capture tour), with saving off, `--no-save`/`--no-analytics`, and when the player switches off "Share anonymous play stats" (Settings, Display). Per the rule above there is no analytics check script.

### Art

All in-game art is drawn in code. Draw new pieces with the shared helpers so they match:

- `painted.gd`: soft shadows and glows, and the ground, prop and figure shaders. `masonry.gd`: stone, tiles, windows, doors, ivy, paving. `figure_art.gd`: robes, faces, hair.
- `sketch.gd` draws still art once into a texture. Maps, props and listeners use it: a twin of the node (`sketching = true`) paints, the shown node only draws the picture. Anything that changes during a round needs its own node (see `fair.gd` `_marks`) or a redraw of the twin (see `listener.gd` `CHANGING`).
- `atmosphere.gd` holds each map's hour, weather and drifting things. A world or prop adds lamps with `lights()` and chimneys with `smoke()`. New maps need a `MOODS` entry.
- Reduce motion must still all of it.

## Commit voice

In this game, describe changes as felt in the village and the ritual, e.g. `Quillmoor University opens: bring the right argument (fourth map)`.

## Publishing

`publish.ps1` and `publish-itch.ps1` need separate authorisation; `.\publish.ps1 -BuildOnly` (export only) is fine for verification.

- They are the shared templates from `../godot_toolkit/templates/`; the work is in `../godot_toolkit/publishing/Publisher.ps1` (override: `-ToolkitDir`), which supplies the Apache `web.htaccess` (`tools/publishing/web.htaccess` here overrides it).
- Exports need the **standard (non-mono)** Godot 4.7.2 console editor matching the installed templates: pass `-GodotExe`, set `GODOT_EXE`, or install at `C:\Program Files\Godot`. `Run.ps1` uses it too.

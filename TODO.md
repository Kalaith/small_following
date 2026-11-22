# Small Following: agent TODO

Updated 16 November 2026. Only outstanding work an agent can do alone belongs
here: bug fixes, required improvements and next steps. Left out on purpose
because they need the owner: playing the abbey by hand and retuning the Pope
from it, the manual release-candidate run, and the release metadata (version
label and date, base currency for the $5 price, supported systems, support
contact).

Direction (owner, confirmed): the complete story through the hilltop abbey
and the Pope; a Steam release at $5; bundled audio, art and toolkit assets
are cleared for commercial use. All six areas are built.

Review basis (16 November): the headless editor import is clean. The project
has no headless checks by design, so nothing else was run, and nothing was
looked at or played.

Project constraint: do not add automated test suites or fixtures. Follow
`AGENTS.md` for parse/import and visual/runtime verification.

## 1. Required

- [ ] **The project still describes a prototype.** `project.godot` says
  "A small, directly controlled cultist in a growing village. Movement and
  round prototype." Replace it, and the `publish.json` description, with
  copy for the complete campaign.
- [ ] **One speech cap rule for every map.** Every gathering and boss caps
  speech at 20 phrases a second; Rosecourt alone turns the excess into
  heavier phrases, so Quillmoor's last talk ranks are partly clipped
  (`docs/MAP_ROADMAP.md`). Apply Rosecourt's rule on every map, then
  update the balance data and the upgrade previews so no rank is wasted.
- [ ] **Version.** `project.godot` has no `config/version`. Add one, show
  it on the title, and carry it into the Windows preset.
- [ ] **Credits and licence notices.** No credits page exists. Add one
  with Godot's licence and third-party notices read from the engine, and
  check the bundled audio, art and toolkit assets for notices their
  licences require.
- [ ] **Windows executable details.** The preset has
  `application/modify_resources=false` and no icon; set icon, product,
  company, version and copyright.

## 2. Verification an agent can do

- [ ] **A scripted pass from a fresh save to the Pope ending** through the
  capture tour, with keyboard and with pad input, then window resizing,
  return play after the ending, a purchase, and recovery from a corrupt
  save (the backup loads). Record what was and was not exercised.
- [ ] **Browser pass.** `.\publish.ps1 -BuildOnly`, serve the web build
  locally and play Bramblewick's first round in Chrome; check the console.

## 3. Steam preparation

- [ ] **A reproducible, version-labelled Windows build** from one commit
  with `.\publish.ps1 -BuildOnly`; record the commit and the build hash,
  and write down the SteamPipe inputs the owner must supply. Keep the
  existing web and itch targets working. Do not upload.
- [ ] **Store copy and a review checklist** in `docs/STORE.md`: short and
  long description, feature list, a screenshot shot list, content
  description, accessibility notes, and blanks for the metadata above.

## Screen fit: a real 1920x1080 layout (from spiritwright, 18 Nov 2026)

Spiritwright (commit `4a335a1`) now lays out at 1920x1080 on a 1080p screen
instead of stretching a 1280x720 layout by 1.5x, so bigger screens show more
room, not bigger text. How it works: `project.godot` has a 1920x1080 viewport
with `stretch/mode="canvas_items"` and `stretch/aspect="expand"`, and
`scripts/ui/screen_fit.gd` (started from `main.gd`'s `_ready` with
`ScreenFit.watch(get_tree().root)`) sets `root.content_scale_size` on every
resize. Windows between 1280x720 and 1920x1080 get one layout unit per
pixel. Larger screens are scaled up so the layout stays at least 1920x1080
(4K doubles), and smaller ones are shrunk to a 1280x720 layout. The Interface
size setting (`content_scale_factor`) still multiplies on top. Use the
toolkit's `res://addons/hatchery/settings/screen_fit.gd` (it also handles
high-DPI screens and takes the smallest layout as an argument) rather than
copying spiritwright's file.

- [ ] `project.godot`: viewport 1280x800 -> 1920x1080 (or 1920x1200 for
  16:10), add `window/stretch/aspect="expand"` (now `keep`, so a 16:9 screen
  gets side bars), override 1280x800 -> 1600x900. Mount screen fit.
- [ ] The big coordinates in `village.gd`, `abbey.gd` and `fair.gd` are world
  positions, not screen ones, so they stay. Check that camera limits and
  zoom use the visible rect so a 1920-wide layout shows more of each place
  and not past its edges.
- [ ] There is no Interface size setting; consider adding one through the
  toolkit's `settings_bundle.gd`.
- [ ] Capture every screen (title, settings, the main play screen and each
  panel/overlay) at 1920x1080, 1600x900, 1280x720 and 1280x800, and look at
  them: nothing pinned to the old 1280 edge, no panel left skinny in the
  middle of a wide layout, no text overlapping. Then play the web build in
  Chrome at a full-screen 1080p window and a small one.
- [ ] Toggle full screen and drag-resize the window mid-screen: anything
  sized once at build time (e.g. `get_viewport_rect()` read in `_ready`)
  must follow `resized`, or it keeps the old width.

## Analytics: anonymous play stats to Hatchery Signals (from one_more_upgrade, 22 Nov 2026)

one_more_upgrade (commits `57848cc` and `19a5af8`) now sends anonymous play
stats to Hatchery Signals, the WebHatchery analytics portal
(`D:\WebHatchery\apps\game_analytics`, live at
`https://webhatchery.au/game_analytics`). The client lives in the toolkit:
`res://addons/hatchery/telemetry/signals_client.gd` (toolkit commit `acd98a2`;
documented under "telemetry" in `godot_toolkit/GODOT_TOOLKIT.md`; the event
contract is `apps/game_analytics/docs/EVENT_CONTRACT.md`). It sends session
start, a heartbeat per minute of active play, session end, once-per-install
milestones and, for run-based games, `run_started` / `run_ended` reports.
Events go out in batches in the background and never block the game. Reports,
milestones and the session end are kept in `user://` until they are delivered.
Every build (editor, local preview, itch, webhatchery.au) sends to the live
portal and tags its source. Reporting is off headless, with `--no-save` or
`--no-analytics`, and when the player turns off "Share anonymous play stats".
Use the toolkit files; do not copy one_more_upgrade's. For a working example,
read one_more_upgrade's `scripts/presentation/main.gd` (search for
`analytics`), `scripts/presentation/settings_flow.gd`,
`scripts/presentation/run_report.gd`, `tools/analytics_check.gd` and the
Analytics line in its `AGENTS.md`.

- [ ] **Register the game (the user's step).** Intake keys come from the
  portal's game registry, not from the game. Ask the user to register the slug
  `small_following` on the Hatchery Signals dashboard's Games page
  (`https://webhatchery.au/game_analytics/games`, admin login) and to give you
  the key it shows (`hs-` and 48 hex digits). The page also shows the finished
  `data/analytics.json`. Do not make up a key. A batch with an unregistered or
  wrong key gets HTTP 403 and is dropped; the game is not affected. If the key
  is not available yet, do the other steps with
  `"write_key": "unregistered-small_following"` and leave this box unticked.
- [ ] **Config.** Add `data/analytics.json` with the key from the Games page:
  ```json
  {
  	"schema_version": 1,
  	"endpoint": "https://webhatchery.au/game_analytics/api/v1/events",
  	"game": "small_following",
  	"write_key": "<the key from the Games page>"
  }
  ```
  The key ships in the build. It identifies the game and is not a secret. This
  game's presets list data files one by one
  (`include_filter="data/upgrades.json,data/balance.json,..."`). Add
  `data/analytics.json` to every preset, or the exported build has no config
  and reports nothing.
- [ ] **Mount the client.** Start it in `scripts/main.gd`'s `_ready` (check it
  lives for the whole launch; if the title scene replaces it, use an autoload
  instead). The pattern:
  ```gdscript
  const SignalsClient = preload("res://addons/hatchery/telemetry/signals_client.gd")
  const SignalsConfig = preload("res://addons/hatchery/telemetry/signals_config.gd")
  var analytics: SignalsClient
  # in _ready, once settings are loaded:
  analytics = SignalsClient.new()
  add_child(analytics)
  analytics.is_playing = func() -> bool: return <in gameplay>
  analytics.start("res://data/analytics.json", SignalsConfig.allowed(),
  		bool(<settings>.value(SignalsClient.SETTING_KEY)), false)  # false: no Steam bridge
  ```
  `is_playing`: true while a round is being played; false on the title and
  settings screens. The client counts active time only while the window has
  focus and either `is_playing` is true or the player gave input in the last
  45 s. The session end is sent automatically on quit.
- [ ] **Opt-out setting.** Settings are `scripts/settings_store.gd` (extends
  the toolkit's `settings_store.gd`) with the toggles drawn by
  `scripts/settings_screen.gd`. Add `SignalsClient.SETTING_KEY: true` to the
  defaults, a toggle labelled `SignalsClient.SETTING_LABEL` ("Share anonymous
  play stats") in the Display section (or the nearest equivalent), and on a
  change call
  `analytics.set_enabled(bool(<settings>.value(SignalsClient.SETTING_KEY)))`.
  one_more_upgrade does this in `settings_flow.gd` (DEFAULTS, WORDS and
  sections) and in `main.gd`'s setting-changed handler.
- [ ] **Milestones.** Call `analytics.milestone_once("<name>")` at the first
  meaningful progression moments. Names are stable snake_case ids, sent once
  per installation, and each must answer a design question ("do players get
  past X?"). Do not report every action. Suggested: `first_round_finished`,
  `first_upgrade`, `first_follower` and `round_<n>_reached` at a few counts.
- [ ] **Run reports.** Each round is a run. Send `run_started` with the round
  number and upgrade levels (id => level map), and `run_ended` with `outcome`,
  `seconds`, followers gained and the upgrades bought. Put the report builders
  in one pure script (like one_more_upgrade's `run_report.gd`: same state in,
  same report out). Call `analytics.run_started(report)` when a run begins
  (send `{}` when a saved run is continued) and `analytics.run_ended(report)`
  when it ends, before the run state is replaced. `analytics.run_seconds()`
  gives the run's active seconds. Reports hold catalogue ids, counts and flags
  only: snake_case keys, ints, floats, bools or id-like strings, one level of
  nesting (an id => count map or a list of up to 64 scalars), 8 KB at most.
  The portal's run view reads `wave`, `floor`, `bosses`, `seconds`, `outcome`,
  `mode`, `killer`, `player`, `enemy`, `lab` and `sets`, so use those names
  where they fit. Other keys are kept too.
- [ ] **Check.** Add `tools/analytics_check.gd` (headless, seconds,
  `extends SceneTree`, prints FAIL lines, exits 1). It must check that
  `SignalsConfig.read("res://data/analytics.json", errors)` gives no errors,
  that every milestone name the game uses is snake_case, and, if the game
  sends run reports, that reports built from scripted play pass
  `ReportRules.problems()` (`addons/hatchery/telemetry/report_rules.gd`) and
  survive `JsonIo.whole_numbers(JsonIo.from_bytes(JsonIo.bytes(...)))` with
  their counts still ints. Copy the optional
  `-- --endpoint=http://127.0.0.1:<port>/events` path from one_more_upgrade's
  check, which sends one real batch to a local server and expects 202. Never
  point it at the live portal. Also run the project's parse check and
  `--headless --editor --path . --quit`.
- [ ] **Docs.** Add an Analytics line to `AGENTS.md`, modelled on
  one_more_upgrade's: the client and where it starts, `data/analytics.json`
  and that its key comes from the portal's Games page, what the reports hold
  (ids, counts and flags only, never free text), when reporting is off, and
  the check command. Add the check to the checks list. Capture the settings
  screen with the new toggle and look at it.

## Rules that still hold

- Progression and preferences save separately; a purchase persists before
  it spends.
- Each map teaches one mechanic and its effects stay local to it.
- Files stay under 800 lines. See `AGENTS.md`.

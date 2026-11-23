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

## Rules that still hold

- Progression and preferences save separately; a purchase persists before
  it spends.
- Each map teaches one mechanic and its effects stay local to it.
- Files stay under 800 lines. See `AGENTS.md`.

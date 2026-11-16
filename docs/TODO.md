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

## Rules that still hold

- Progression and preferences save separately; a purchase persists before
  it spends.
- Each map teaches one mechanic and its effects stay local to it.
- Files stay under 800 lines. See `AGENTS.md`.

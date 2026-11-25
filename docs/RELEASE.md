# Release record

What an agent built and checked for the Steam release, and what the owner must
still supply. Store copy is in `docs/STORE.md`.

## Release build (25 November 2026)

- Commit: `09f0899a43aca803fb573ebfd1de0766d7041e93` (clean tree).
- Command: `.\publish.ps1 -BuildOnly` with the standard Godot 4.7.2 console
  editor (`C:\Program Files\Godot\Godot_v4.7.2-stable_win64_console.exe`).
- Output: `builds/publish/722bb9fec7f643cca149d96ce5becd75/` (Git-ignored),
  holding `windows/SmallFollowing.exe`, `small_following_windows.zip`, `web/`
  and `manifest.json` (SHA-256 of every file).
- Windows ZIP SHA-256:
  `666B83BFFCD70C8C815AA629D02ED2E102F9D178F2CF9AECED7C10E68F6B22B6`.
- The executable reports version 1.0.0.0, product "Small Following", company
  "WebHatchery", copyright "© 2026 WebHatchery", and the hooded-cultist icon
  (`assets/icon.ico`, rendered from `assets/icon.svg`). The version comes from
  `application/config/version` in `project.godot`, the one place to change it.
- The web and itch targets still build from the same command. Nothing was
  uploaded or published.

To reproduce: check out the commit, run the same command, and compare the
manifest. The build folder name is random per run; the contents are what count.

## SteamPipe inputs the owner must supply

- Steamworks App ID and the Windows depot ID.
- A Steam build account with SteamCMD (or SteamPipe GUI) signed in by the owner.
- `app_build_<appid>.vdf`: `ContentRoot` = the `windows/` folder of a build
  like the one above; `LocalPath` `*`, `DepotPath` `.`, recursive.
- `depot_build_<depotid>.vdf` for that depot, and the branch to set live.
- Launch option: `SmallFollowing.exe`, OS Windows, 64-bit.
- Steam analytics tagging: `scripts/analytics_wiring.gd` passes `false` for the
  Signals client's `steam` flag, so a Steam build reports as `desktop`. Decide
  whether Steam builds should report as `steam` (needs a Steam build feature or
  flag) before uploading.
- Release metadata still open: final version label and date, base currency for
  the $5 price, supported systems, support contact.

## Verification pass (25 November 2026)

The capture tour's campaign mode plays a fresh save to the Pope's ending on its
own save files (the player's save is untouched):

    Godot --path . --audio-driver Dummy --script res://tools/capture.gd -- --campaign

Exercised, and passing:

- A fresh save starts round 1 in Bramblewick and is written at once.
- Keyboard (D, Up arrow) and pad (left stick both axes, A for next round)
  through the real bindings via `Input.parse_input_event`; Enter starts a round.
- Round 1 earns donations; U buys the cheapest rank; the purchase is on disk
  before play continues.
- Window resized mid-round to 1920x1080, 1600x900, 1280x720 and back to
  1280x800 (`docs/verification/pass_resize_*.png`).
- Travel to the abbey with a full build and the King's approval; the Pope's
  win through the real path (convinced, roster, ending) shows the ending;
  Enter closes it and play goes on after it.
- A damaged save loads its backup and keeps the purchase.

Not passing, reported for the owner's retune of the Pope: with every rank
bought, a script that teleports to the nearest unwon crowd and to the Pope when
his ears open raised 14 to 17 of the 19 advocates he needs and moved him only
76,000 to 87,000 of his 700,000 conviction in each 30-second round, over four
rounds. In the pass the win was then staged. A human route may do better, but
this suggests the Pope may not be winnable as tuned.

Browser pass: the web build from the release commit, served locally, in
Chrome: title, Play, tap-to-walk, Wellside neighbours recruited, round end and
the ritual circle all worked; the console showed only the engine's start lines
and "starter scene ready", no warnings or errors. Note: analytics is on in a
normal browser run, so that round was reported anonymously to the live portal.

Not exercised by an agent: real game pads and keyboards, audio and its mix,
feel, a human playthrough of the abbey, the Windows executable run by hand,
Steam overlay and Steam Deck.

## Found and fixed during the pass

- Analytics: with more than 160 upgrade ranks bought (late game), every round
  report was dropped by the portal's key limit. Reports now list only the
  current area's circle.

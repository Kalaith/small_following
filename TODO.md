# Small Following: agent TODO

Release scope is the six-area campaign through the hilltop abbey and the Pope, at the planned $5 price.

The Pope was retuned on 23 December 2026 so he can be won (`docs/RELEASE.md`). The build
named there predates that, the pause, the controls and the save changes, so make a new one
(`.\publish.ps1 -BuildOnly -Windows`) before the task below. Keep the project's restriction on new
tests, scripts and fixtures.

## Next agent tasks for Steam

- [ ] Verify the candidate survives moving the install. Extract the Windows ZIP identified
  in `docs/RELEASE.md` into a clean folder and automate a round and a purchase through the
  executable, using a disposable profile with sharing off. Launch a second copy from a
  different folder with the same profile. Verify the rank, donations and interface-size
  preference survive. Record the ZIP hash and results using the existing release notes.

## Rules that still hold

- Progression and preferences save separately; a purchase persists before
  it spends.
- Each map teaches one mechanic and its effects stay local to it.
- Files stay under 800 lines. See `AGENTS.md`.

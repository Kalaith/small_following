# Small Following: agent TODO

Release scope is the six-area campaign through the hilltop abbey and the Pope, at the planned $5 price.

The existing campaign capture stages the Pope's win after its route falls short. Use
the current capture, game data and executable for this pass. Keep the existing tuning
and the project's restriction on new tests, scripts and fixtures.

## Next agent tasks for Steam

- [ ] Calculate what the abbey allows in one round. From the live abbey data,
  `scripts/pope.gd` and procession rules, derive an optimistic ceiling on advocates and
  conviction with all ranks bought. Account for arrival time, plea rate and direct
  preaching once the Pope listens. Compare it to the existing campaign capture in
  `docs/RELEASE.md`. State whether the target is mathematically unreachable or the route
  is still unproven. Keep this pass to measurement.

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

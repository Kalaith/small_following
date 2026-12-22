# Map roadmap

The order of maps and the one new mechanic each one teaches. Bramblewick,
Bellmarket, the Lantern Fair, Quillmoor, Rosecourt and the abbey are implemented;
the abbey is the final map. The plans for the implemented maps were retired
once built (they remain in Git history); `data/balance.json` and
`data/upgrades.json` are the source of truth for their numbers.

| # | Map | New mechanic | Final person to convince | State |
| --- | --- | --- | --- | --- |
| 1 | Bramblewick (village) | Debate opponents and their villagers | Priest of Bramblewick | Implemented |
| 2 | Bellmarket (market) | Locked listeners opened by introductions; the amber Market Hand | The Guildmaster | Implemented |
| 3 | The Lantern Fair | Interest against Distraction: a hard threshold with many ways over it, fast drain, stolen audiences; the moss-green Barker | The Ringmaster | Implemented |
| 4 | Quillmoor University | Prepared arguments: academics only hear their own faculty's argument | The Rector | Implemented |
| 5 | Rosecourt (the King's garden) | Whispered introductions: who you win first opens who listens next | The King | Implemented |
| 6 | The hilltop abbey (final map) | The procession: everyone won walks to the Pope and pleads for you, and he is moved only by those advocates | The Pope | Implemented |

Each map asks a different question:

- **Bellmarket:** what have you bought?
- **The fair:** are you interesting enough?
- **Quillmoor:** did you bring the right argument?
- **Rosecourt:** who have you already talked to today?
- **The abbey:** who will stand beside you?

Story thread: the cultist brings each earlier map's leader before the Pope: the
Priest, the Guildmaster, the Ringmaster, the Rector and the King. A finished circle opens the
road on even with bosses left behind, but the won leaders stand beside the
throne, and everything said there moves the Pope only by their share: two of
five, two fifths. The Pope takes his seat for a pilgrim who has mastered every
follower inscription (the
helper, Market Hand, Barker, Teaching Assistant and Page nodes, and the abbey's
own Company). The Pope's ears stay closed until enough of the won stand before
him, and only they move him until then, so no cultist reaches him alone. His
conviction, the advocates he needs and every plea are in `data/balance.json`
("abbey"). A full abbey circle is needed to win; the abbey's round is 30 seconds.
Winning him shows the campaign's ending ("abbey.endings"): the true one with all
five leaders, otherwise a chapter for each one missing (without the Priest, he
declares himself the new Pope). Before the true one, a
short scene plays (`scripts/pie_ending.gd`, beats in "abbey.pie"): Gerald brings
a pie to supper, turns out to be a demon, and everyone has a slice. Winning a missing leader later lets the Pope be
faced again for a fuller ending.

Shared rules for every new map:

- **One new mechanic.** Each map introduces one.
- **Opening without new upgrades.** Easy opening groups convert with the
  build carried in, before any of the map's own upgrades.
- **Bosses.** Four, in Bramblewick's pattern, where the map has bosses.
- **Upgrade circle.** Each map has its own purple circle of about 36 nodes.
- **Local effects.** The map's effects apply only on that map.
- **Access.** A map opens from the previous map's completed circle. The
  password list shows every implemented area.

Speech cap (every map): no gathering or boss hears more than
`round.max_phrases_per_second` phrases a second (`data/balance.json`); speech
beyond it turns into heavier phrases (`scripts/speech_cap.gd`), so no talking
rank is wasted anywhere.

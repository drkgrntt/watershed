# Story development

Working notes. Nothing here is settled unless it also appears in `docs/design.md`.

## The problem

The story and characters are the strongest pull in this project. The first dungeon was built before there was a plan for what it holds, and it lost energy. The aim is to design the story deeply first, so later building starts from a large, clear picture.

## Ideas explored

- **Design from the inside out.** Decide what really happened in the valley, then who knows which piece, then where each piece physically lies. Dungeons follow from that. The truth can stay unexplained on screen and still be known to the author.
- **The center is still blank.** `docs/design.md` has the sides, cast, acts and endings, but lists these under "Needs iteration" or "Open questions": what the valley people were tending, what Jonas Pell knows, why the player matters, what Eben does.
- **The mine has no secret yet.** The sealed section (`docs/design.md`, "The mine") is built around Jonas's secret, which is not written. Two floors exist in greybox.
- **Depth of planning.** Go very deep on story, which is cheap to change on paper. Stay looser on puzzle and room detail, which is learned by playing. A dungeon plan can say what happened there, what is found, whose story it moves and how it should feel.

## Where we landed

- The development of the story through its beats, and the characters, are worth building on.
- The cast stays as it is for now. More characters would be too much.
- Notes live here as we go. `docs/design.md` changes only when something is settled.

## What we set aside

- Adding new characters. Possible later, not now.

## Tensions and tradeoffs

- "Fun without the story" is a good test for mechanics, but it should not mean mechanics always get designed first.
- Designing far ahead risks detail that playtesting would overturn, mostly at the room and puzzle level.
- About thirteen characters with schedules and trust is already a lot. Deepening them may show that some should merge.

## Open questions

- What really happened at the founding, and what lies under the water?
- What were the valley people tending?
- What does Jonas Pell know about the mine?
- Who is the player, and why do they matter? (Everyone else has a want, a fear and a contradiction.)
- What is Eben's drastic act, and can it be stopped?
- What does each ending cost, in each character's terms?

## Setting and map (exploring)

- **Town off to one side** (like Mabe Village) over a central hub (like Clock Town). The story is about a town that thinks it is the center. Town behavior can still be dense and scheduled.
- **Reservoir in the middle**, town on the near shore, hills on the far shore. Each drop opens the middle and brings the sides closer. The steeple is the always-visible mystery.
- **Arrival versus the way out.** `docs/design.md` has arrival from the dry west edge but the city road below the dam. Leaning: arrive over the dry hills on purpose.
- **Redoing the current town layout is acceptable** (`tools/town_plan.py`).
- **Preference: lock-and-key, mostly linear progression**, closer to Link's Awakening than to Echoes of Wisdom.
- **Believable gates wanted**, since trees do not fit a drought: rockfall, dry thorn, deep mud, gullies, owned fences, water, thirst.
- **Sketched size (not settled):** about 10 by 8 screens, town 12 to 14.
- **Dungeon count.** `CLAUDE.md` says three; `docs/design.md` lists seven places. Sketch: mine, drowned church, founders' crypt, with the dam as finale.
- **Each dungeon advances the story to the next beat** (as in Link's Awakening), so dungeons line up with the acts. Sketch: Act 1 mine, Act 2 drowned settlement, Act 3 founders' crypt, Act 4 dam. The drowned church, fully exposed by the third drop, still needs a role.

## The founding (exploring)

- **Liked:** not a battle. Something that looked lawful, such as water or food traded for land during an earlier drought (Genesis 25 and 47). The stewards repeat it today, and Mr. Lott is about to do it to the town.
- **Set aside:** a darker, plainly violent founding. It removes the ambiguity.
- **Goal:** it should not be clear that what happened was evil. It should resemble real life.
- **Tension:** `docs/design.md` speaks of the founders' sin, a land grab justified by a verse, Naboth's vineyard, and a crypt inscription about building a town with blood (Habakkuk 2). These may be too damning for the new direction.

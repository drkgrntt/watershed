# Story development

Design notes ahead of any building. `docs/design.md` has not been changed yet, and where the two disagree, see "Conflicts with the design doc" below.

- **Settled:** agreed in discussion.
- **Leaning:** liked or half-agreed, could still change.
- **Open:** not decided. Suggestions are marked as such.

## The problem

The first dungeon was built before there was a plan for what it holds in story terms. The aim is to design the story and characters deeply first, so later building starts from a large, clear picture. Go deep on story, which is cheap to change on paper, and stay looser on room and puzzle detail, which is learned by playing.

## Settled

### Scope and shape
- The existing story development through its beats, and the characters, are the foundation.
- No new main characters for now.
- Mostly linear, lock-and-key progression, closer to Link's Awakening than to Echoes of Wisdom.
- Each dungeon moves the story to the next beat.
- One required, unmissable reckoning per act. It should be obvious that more is going on underneath.

### The founding
- Not a battle. Something that looked lawful, with real ambiguity about whether it was evil.
- The valley people could not pay what was agreed. They offered what they could, and it was not accepted.
- What they offered was mostly service and protection, with meager goods: clearly good to the townspeople, but behind the scenes (as David's men were to Nabal's shepherds, 1 Samuel 25).
- The refusal was not simple cruelty. It was not the agreed price, and the other side could not afford that much generosity.

### People
- The town says "hill folk". They call themselves "valley people". These notes use "valley people".
- Amos nudges the player to talk to people and not keep to themselves, because that is what he did and regrets. Never said outright.
- Amos visits the water, silently.

### The mine
- The secret: valley people came to rescue town miners and some did not get out. Jonas Pell knows.
- The player brings something from the hills out of the mine, and it must be clear that Jonas is the one to show.
- Act 2 does not start until the morning after the player has faced Jonas.

### Endings
- Every ending is happy at face value with bitter side effects, the shared one included.
- In the valley ending the town is diminished, not lost, and may begin asking the valley people for help.

### Economy
- No coins. Food and goods come as gifts, or go "on the book" as a tab.
- No soft lock on food, and no endless food that makes the player unkillable.

## Leaning

### Map
- Town off to one side, as Mabe Village is, not a central hub.
- Reservoir in the middle, town on the near shore, hills on the far one. Each drop opens the middle and brings the sides closer. The steeple is the always-visible mystery.
- About 10 by 8 screens, town 12 to 14. Redoing the current town layout is acceptable (`tools/town_plan.py`).
- Believable gates: rockfall, dry thorn, mud, gullies, owned fences, water, thirst.
- Arrive over the dry hills, even though the road to the city is past the dam.

### Dungeons
| Act | Dungeon | What it gives |
| --- | --- | --- |
| 1 | Mine | Something was hidden |
| 2 | Drowned settlement | People lived here and lost it |
| 3 | Founders' crypt, then the drowned church | Who did what, and how |
| 4 | Dam | What the player will do |

### The agreement
- A right of redemption: land traded for food in a dry year, to be bought back at a stated price (Leviticus 25:25-27).
- The dam put the land under water, which quietly ended any chance to redeem it. The falling water reopens the question.

### Timeline
- Three or four generations: Jacob Weller (the agreement), his son (the dam), Mr. Weller, Abby.
- Roughly: founding 90 years ago, dam 45 years ago.
- Two past droughts (one drove the dam, one the dam carried the town through, about 20 years ago), with a third arriving now.

### The player
- Starts on the town's side by circumstance.
- Stoic and not opinionated, like Link. Friendly, doing a job, willing to hear everyone out.
- Stance shows through actions. No blood tie is needed to matter. The survey serves Mr. Lott, which is the player's stake.

### Amos
- A good man who made a mistake while doing a job, missing or ignoring warning signs, and understanding too late. Carries guilt.
- Came from outside and learned the history only by surveying.

### Mr. Weller
- Knows more than the town does. A land debt cannot be settled with service he never asked for.
- May be leading some valley people on, intentionally or not.
- What he admits depends on who is asking, when, and their history.
- His answer at the end depends on the ending: yes (shared), no (town). Valley and Lott are open.

### Valley people
- Some, stirred by Eben, steal or sabotage. Others quietly and apologetically put it right. To the town it all looks the same.
- The practice of helping continues today.

### Structure
- Big beats wait for the player instead of the clock.
- Unmissable: act-opening cutscene, the reckoning, end-of-day cutscene before the next act.
- Missable: each person's first thing said in an act (then a repeatable line), post-dungeon lines, trust dialogue. Suggested rule: missable things deepen the story but are never needed to follow it.
- A main-path-only playthrough has a default ending, probably the worst.

### Act 1
1. Amos stops on the last dry rise and sends the player ahead.
2. First names in town.
3. Errands and surveying introduce people and ground. The hats seen at a distance. A miners' tag board.
4. The mine, opened to find water (a spring that feeds the town's wells), with Lott's interest behind the survey. The official map is wrong.
5. The find: a hill folk hat (or coat, or tool), possibly with remains, and an examine line that prompts the question.
6. The reckoning with Jonas.
7. The sluice is broken and the town turns.
8. First drop: rooftops.

### Early play
- Walking and meeting people, small errands that teach the staff, a base surveying mechanic taught in town. Ore from the mine pays down the book.

## Open

### The center
- What lies under the water, and what are the valley people tending? Suggestion: the valley itself, including the people who took it.
- What exactly was agreed, and what happened on the day of the refusal?
- What is the price of redemption, and does the right still stand?

### People
- **Amos:** why come back? Suggestion: Weller asks, and Amos accepts because someone else would draw it carelessly. Also whether a valley guide looked after him on the first survey.
- **Amos and the player:** how close, and does it read differently from each side? Suggestion: attached but never stated as father and child.
- **The player's name.** Suggestion: player-chosen, with most people using a role until they trust you.
- **Weller:** the one private truth under his varying answers. Suggestion: he knows it is not a bargain for all of them, and needs it to be. Possible memory: as a boy he saw people turned away.
- **Weller if Lott wins.** Suggestion: he stays with Mary's grave on land with no water.
- **Valley motives:** love, duty, hope, a running claim. Suggestion: all of these in different people, with some cairns as a tally.
- **Jonas:** bitter because he owes them? Suggestion: he vowed something underground and never paid it (Jonah 2:9, 4).
- Not yet discussed in depth: Abby, Eben, Adah, Mattie, Lyle, Obie, Pete, Sammy, Davy, Lott.

### Story
- **Eben's drastic act.** Suggestions: he tells them to stop helping, then possibly moves on the dam, with Abby meeting him on the way as Abigail met David.
- **Default ending.** Suggestion: Lott wins. The player did the job, and it looks like success. It repeats what Amos did.
- **Valley and shared endings.** Suggestions: going home and burying their dead; everyone has less and the arrangement must be kept up.
- **The sabotage.** Suggestion: one group breaks the sluice, another is seen trying to mend it.
- Acts 2 to 4 have not been walked through.

### The mine
- Clue to Jonas. Suggestion: his numbered brass tag tucked in the hat, with the number shown in town beforehand.
- Timing of the collapse, which decides who in the hills remembers it.
- His helmet lamp as a reward after the reckoning, giving a reason to return.
- Sammy as the one who voices questions, since there is no Zelda-style companion. Reactions to finds differ by who is shown.

### Play and writing
- Surveying shape. Suggestion: plant the staff, sight a landmark from two spots, and the ground inks onto the map. Few sightings, never completionist.
- Place names as part of surveying, with whose names go on the map mattering at the end.
- Food limit. Suggestion: limit what can be carried (a small satchel), not what can be had.
- Church. Suggestion: daily service, one sermon per act, no days of the week.
- Amount of dialogue. Suggestion: one repeat line per person per act, more only where there is something to say.

## Set aside

- New characters: too much to take on.
- A plainly violent founding: it removes the ambiguity.
- A free return of the land after fifty years (jubilee): nobody would seriously agree to it.
- Seed or goods as the main offering: service and protection fit better.
- Weller knowing only the conclusion of an old story: he has to know the help continues.
- A cord as the mine find: too easy to miss.
- Coins and shops.
- A "secret heir" tie for the player: not needed.
- Blackmail as the reason Amos returns: too overt.

## Conflicts with the design doc

To resolve when `docs/design.md` is updated.

- It speaks of the founders' sin, a land grab justified by a verse, and Naboth's vineyard. The crypt inscription about building a town with blood may now read as too much of a verdict.
- Mr. Weller (sixties) loses a sister and Eben (forties) a son "in the drought years". One drought does not fit both.
- It lists seven dungeon places; `CLAUDE.md` says three.
- Arrival is from the dry west, while the city road is below the dam.
- The drowned church is exposed by the third drop, after that act's dungeon.
- The helmet lamp is needed for deep bad air, but Jonas's trust comes only after the first visit.
- The built mine floors predate this story.

## Tensions and tradeoffs

- "Fun without the story" tests mechanics. It should not force mechanics to be designed first.
- Ambiguity needs definite facts and an open judgment. Neither side can become saints.
- Surveying and the book are new systems in a project that wants to stay small. Rough size: surveying medium, the book small.
- Act-aware and first-time dialogue does not exist yet: `scripts/dialogue.gd` selects by trust only. Rough size: small.
- Redoing the town map and writing this much story are both large.

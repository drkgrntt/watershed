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

### Act shape
- A dungeon is the climax of its act. Getting to it is its own stretch of play, with its own steps (as in the Zelda games).
- Surveying has to be fun or be no big deal.
- Not fetch quests. Trust is earned partly by small tasks, and each is something the player does.
- Test for any step on the road: would it still be fun if the person asking were a grey box?
- Movement and hooking in the current build were fun to mess around with.
- Leaning: surveying is no big deal. The map fills in by walking, with a handful of deliberate sightings per act that open particular locks.
- Suggestion for the Act 2 road: flour errand and Adah's request; mud between the player and the settlement; Pete's boat after a couple of small jobs; cairns that point to places below (Sammy notices); a last shut door, such as a guarded shore.

### Dropped location
- No ghost town. The one real fight moves somewhere else.

### The founding
- Not a battle. Something that looked lawful, with real ambiguity about whether it was evil.
- The valley people could not pay what was agreed. They offered what they could, and it was not accepted.
- What they offered was mostly service and protection, with meager goods: clearly good to the townspeople, but behind the scenes (as David's men were to Nabal's shepherds, 1 Samuel 25).
- The refusal was not simple cruelty. It was not the agreed price, and the other side could not afford that much generosity.

### Water and geography
- Ridge, then hills, then the valley floor, with the dam at the narrow mouth and the river and city road below it. The town sits beside the reservoir, not past the dam.
- Hill streams run only after rain. Water passes through the hills and collects at the bottom, so the valley people live on small springs.
- Opening the dam gives back the old land and the river, and loses the stored water. In a dry year everyone would live on whatever is arriving.
- So opening it mid-drought gets the land back and pours away the last water, which is a reason most valley people might not follow Eben.
- The shared ending can be concrete: keep the dam but hold it lower, some old land stays dry, and both sides live with less.

### People
- The town says "hill folk". They call themselves "valley people". These notes use "valley people".
- Amos nudges the player to talk to people and not keep to themselves, because that is what he did and regrets. Never said outright.
- Amos visits the water, silently.

### Adah and Eben
- Adah believes the offer from the founding is still open: it was never withdrawn, so she keeps helping.
- "Mother" is an honorary title among the valley people, not a family tie to Eben.
- In the drought Eben did get some water for their son. It was not enough, or not good enough, and the child died. The resentment does not need perfect logic.
- Eben's pride was too great to move into town and get the child well, through the door that was generally open. It would not have been great enough to refuse a direct offer to nurse him, and Mr. Weller made none.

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

### The day of the refusal
- A dry year, when the price came due. The valley people brought mostly a promise of work and watch, plus some goods. Jacob Weller did not shout or drive anyone off, and did not accept it as payment. The goods were left on the step.
- Jacob used them, since letting them spoil does no one any good. "I didn't ask for this."
- Jacob actually repaid it, which is what muddies things: they could read it as dealing still open, he as a thank-you apart from the debt.
- It happens promptly, such as the next morning.
- No flashback. The player pieces the day together from what is left of it. Suggestion: Jacob's ledger on one side and what Adah was told on the other, agreeing on facts and differing on meaning.
- The door into Act 2: the pattern repeats in the present. Some valley people do the town a good turn (such as mending the sluice), and the next morning Mr. Weller has the player carry flour up the hill without saying what it is for. A likely first real meeting with Adah.
- Suggestion: the player chooses how to hand it over (thanks, payment, or just set down). Small, and nothing locks.
- What sends the player into the drowned settlement is something personal (Adah's husband is the obvious thread), and/or something showing why the land was worth wanting back.
- Suggestion: surveying continues. Town, then the mine checked against its wrong map, then the hills, then the exposed settlement, which nobody planned for and more than one person wants drawn.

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

### Eben
- Used to be the most faithful at keeping the offer open. Now holds that the answer was no.
- Went to Mr. Weller once, during that drought, and has not asked again in about twenty years. The new drought wakes it.
- Their own refusal in miniature: they gave for years without counting, and what came back was measured.
- Was young and not yet a leader then. Mr. Weller heard later that people in the hills died, and did not connect it, or did not let himself.

### Weller's open door
- Anyone who moves into town gets the same water as everyone else, so as Mr. Weller sees it the promise was never broken.
- Moving in would mean leaving the cairns and ending as a people. It is a second offer not accepted, this time from the town side.
- A few may have said yes (Obie's grandmother).

### Valley people
- Some, stirred by Eben, steal or sabotage. Others quietly and apologetically put it right. To the town it all looks the same.
- The practice of helping continues today.
- Their home in the hills is livable but rough: not nomads, and not quite a built village either. Many have left over the generations, and more may.
- Descendants stay for ordinary reasons (born there, family, cost of leaving). For some, the right of redemption also lapses in spirit if nobody is left to claim it.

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

### Roads, first sketch (all suggestions)
| Act | Road to the dungeon | Feel |
| --- | --- | --- |
| 1 | Small jobs that teach the staff; the mine entrance has caved in; follow a dry ditch to another way; gully and boar; lantern oil | Learning, close to town |
| 2 | Flour errand and wolves; sling from Davy; mud; Pete and the boat; cairn lines; guarded shore | Open ground, mud and water |
| 3 | Walk Amos's old dam line station by station, sighting what they sighted, toward their confession | Far out, climbing and sneaking |
| 4 | Rain turns known gullies into rivers; old routes break, new ones open; trusted people open ways into the dam | Everything at once |

- No rain before Act 4. The Act 3 church flood comes from tampering with water held upstream (a sluice at the dam would only drain away from the church).
- Act 4 flips the stakes: baked ground sheds water, the reservoir climbs fast against a neglected dam, and one storm does not end a drought. Someone has to work the gates.
- Endings come down to where the water is left: high, let out, held lower, or piped away. Lott needs signing settled before the storm, since a signature is not a gate.
- New things to do in later acts are thin. The design doc's waders are one candidate.
- The fight: suggestion is the scavenger crew picking over the newly exposed settlement in Act 2.

### Act 3
- A combined crypt and church dungeon works, perhaps one smaller leading into the main one (as Gerudo Fortress to Spirit Temple, or Bottom of the Well to Shadow Temple).
- The later acts can be bigger and more complex, since the game has developed and should be harder there.
- Suggestion: the player is sent to find the written agreement as part of the job, because a buyer will not pay for land without clear title. It is expected to show nothing. Holding the paper to block a signing was rejected as silly.

### The drowned church
- Having been under water, it carries damage, falling debris and cave-in risk.
- Suggestion: a vertical dungeon, learned going down and escaped going up in the flood, with the bell as the set piece. Height and what floats or falls set it apart from the mine (darkness, air) and the dam (machinery, storm).

### What the agreement says
- The land was given up for food in a dry year. The valley people or their descendants may buy it back, with no end date, for a stated measure of grain with increase, or for such other payment as the holder will accept.
- So whether decades of help count is the holder's choice, not a loophole.

### How endings are reached
- No hard branch or final menu choosing an ending, and not a last-minute persuasion of Mr. Weller.
- Trust and the player's actions along the way decide it. Many different natural paths funnel into four outcomes.
- Possibly, late on, the player can still change standing with some people to reach a different outcome.
- Suggestion: no score. Each key person ends up willing or unwilling to do one thing, for reasons the player has seen, and who is willing decides the outcome.

### Ending logic, first sketch (suggestion)
| Weller refuses to sell | Weller accepts the offering as payment | Eben is willing to wait | Ending |
| --- | --- | --- | --- |
| No | No | either | Lott |
| Yes | No | either | Town |
| Yes | Yes | No | Valley |
| Yes | Yes | Yes | Shared |

Each column is itself built from several people and actions.

### Under the water
- Agreed: one shared place under the water, with people's reasons splitting around it. It gives the player somewhere to arrive.
- No single reason holds everyone. Those still there each have a real one, mixed with personal things. Those with weaker reasons have mostly left.
- Biblical sources liked: stones set up where water covers them, for children to ask about (Joshua 4); an oath not to leave someone behind (Genesis 50, Exodus 13); a broken sworn word, and a watch kept until rain (2 Samuel 21).
- Suggestion: Adah holds the oath about someone under the water, with her husband there too, so duty and love are hard to tell apart.
- Suggestion: Eben holds the broken word, a debt nobody has answered for. Their son is buried in the hills, not under the water. Adah is waiting to give something and Eben to be paid, so they stay side by side for nearly opposite reasons.
- Suggestion: the place is a set of stones. Adah sees an oath, Eben sees proof of what was owed, the town sees old rocks.
- Suggestion: each person becomes willing or unwilling for their own reason, not the valley people as one.
- An idea from Wind Waker worth testing: some of what is down there may be better let go.
- The oath is about whoever led the valley people there, buried among the stones. It is a promise given about one person, not only "our dead are there".
- The oath, in plain words: "we will not leave you until you lie in your own land." This ties it to the right of redemption, so the written agreement is about a promise as much as acres.
- The founding trade put that grave on the wrong side of the oath. The dam put it where nobody could stand beside it. The falling water makes it reachable again, and a big storm could take it away.
- When the oath is kept, they are free to stay and free to go. Some may leave once nothing holds them.
- Adah and Eben argue over moving the grave to the hills: Eben says do it and be done, Adah refuses because the hills are not their own land in the sense sworn. Neither is foolish.
- Suggestion, by ending: Valley keeps the oath; Shared keeps it only if the grave is above the new waterline; Town leaves it unkept and someone goes on watching; Lott means it can never be kept.

### The one in the grave
- The player learns a little about them across the game.
- Remembered as wholly or mostly good, even legendary, for saving the people. Not a nuanced figure. The feeling has to be strong to last this long.
- Something about the valley must explain why settling there saved them in a drought. There may be a spring, not as the center, or there was water then that is long gone.
- A local legend that reaches the townspeople too, as admiration of a lesser degree.
- Agreed: hidden water under dry ground is special enough. The water was there but unseen, and this person knew where to dig, which makes the person the wonder more than the place.
- Suggestion: the wells were shallow and needed keeping, and have silted up or gone under. Reaching them again does not end the drought. Part of what survives is knowing how to find water, which can still be learned.
- Suggestion: Adah's song draws on the well song of Numbers 21:17-18, where the well is dug with staves, which fits the player's probing staff.
- Suggestion: the town has a rhyme or nickname for the same person without knowing whose it is, and the player later realizes the two are one.

### The stones in play
- Agreed order: see them early (Act 2, drowned settlement), understand them later (Act 3), risk them at the end (Act 4 rain).
- They must be noticeable and clearly intentional. The player does not know what they are, but cannot mistake them, or the later connection is too easy to miss.
- The center gets no dungeon of its own.
- Suggestion: tall stones in a ring facing one flat one, unlike anything else around. The music drops out inside. The player sketches them, so the shape is in their notebook later.
- Suggestion: people react differently to the sketch (Adah goes quiet, Mr. Weller dismisses it too quickly, Sammy counts them and the number turns up in the town rhyme).
- Liked: Amos saw the ring while drawing the dam line, asked about it, and let it go.
- Whoever built the dam was flooding a settlement anyway, so the ring needs no special explanation or contempt from them. Even knowing it was a grave, it was no worse than flooding anything else. They did not much care.

### Living side by side
- The two lived nearby but distinct: the town up high, the valley people down by their wells and the stones. The dam was the rift, using what the earlier trade allowed. This replaces any picture of them being driven out at the founding.
- Most moved to the hills when the dam went in, with the town's door open behind them, and resented it. Some had already moved toward the hills at or after the founding out of discomfort, so it was not a sudden surprise.
- The discomfort comes from the newcomers' ways more than prejudice: new works making old ones look poor or unintentionally harming them, or systems the valley people did not want.
- Idea: a naming difference. The valley people use the plain name of their home, the town calls it "Old" something. Whose name the player writes on the map can matter. The name itself is not chosen.
- Agreed: the town's deeper wells can be part of why the valley people's shallow wells failed and they fell short, but it stays uncertain. It was also a dry year, and nobody knew at the time.
- Suggestion: fences, and a counted ledger where people used to give without counting, as smaller everyday frictions.
- Agreed: one of Eben's parents first claimed the town's wells were the cause, and it was dismissed as unfounded. Later the dam went in over those wells.
- Suggestion: Eben, raised on that story, raises it again (when going to Mr. Weller for the child, or in the new drought) and hears it dismissed a second time.
- Suggestion: surveying lets the player compare the old wells with the town's deep ones. It makes the claim plausible without proving it, and who they show matters.

### Oaths as a thread
- Agreed: Jonas's unpaid vow foreshadows the oath at the stones. A small, personal vow in Act 1, then one still being kept generations later.
- The intent is not a moral against swearing oaths. The interest is that an oath nobody needed can become very costly (Jephthah in Judges 11, Saul in 1 Samuel 14).
- No character draws the comparison or states what scripture says about vows. At most an underlined verse, without comment.
- Unsignaled, never required. Each vow is clear on its own (who promised, what, what it cost), and a player who misses the link loses nothing.

### Recurring threads
A list to check new scenes against, not a set of things the game has to hit. None is signaled.

**Help offered, not accepted.** The spine, since the ending turns on it. Seen in the goods on the step, Weller's open door, Eben's pride, the flour errand and the final acceptance.
- Pride is at its heart, with a lesser worry about setting a precedent.
- Not every refusal is pride. Adah refusing to move the grave is the deliberate exception, being faithfulness. Otherwise the moral shows.
- Ties: Abram refusing a gift "lest thou shouldest say, I have made Abram rich" (Genesis 14:23); Naaman nearly walking away from a cure until their servants talk them round (2 Kings 5).

**Seeing something and letting it go.** Amos and the ring, the parent's claim about the wells, Weller not connecting the deaths in the hills. The player can break it by asking again.
- Amos's is ease more than pride (they had a job to finish). Dismissing the claim is nearer to pride.
- Ties: "we would not hear" (Genesis 42:21); "Behold, we knew it not" (Proverbs 24:12).

**Giving freely against counting.** The book, Abby forgiving debts, Eben giving up on uncounted help, "I didn't ask for this."
- Ties: land mortgaged for grain "because of the dearth" (Nehemiah 5), very close to the founding; release of debts (Deuteronomy 15); jubilee; the vineyard owner's pay (Matthew 20); the shrewd steward (Luke 16), which fits Abby if the reasons are not entirely clean.

**Under the surface** (an image more than a human failing). Hidden water, the drowned settlement, the mine, what Jonas has not said.
- Ties: "like deep water" (Proverbs 20:5); the stopped wells (Genesis 26).

Also close: the poor wise man who delivered a city and was not remembered (Ecclesiastes 9:14-15), near to the one in the grave and the town rhyme.

### Act 4 climax
- Agreed: full completion is separate from which ending you get. Endings come from the key people; completion is an optional, much more demanding layer.
- Liked: the climax is a real, fun challenge on its own. Finishing nearly everyone's story transforms it, as collecting every mask does for the Majora's Mask final fight, and it has to feel truly earned.
- Suggestion: no villain. The storm against a neglected dam: rising water, loose debris, jammed gates, using everything the staff does.
- Suggestion: each person who comes takes one hazard away (Pete's boat, Jonas bracing a gallery, Davy with the wolves). The reward is company.
- Suggestion: the goal is the same in every ending, to get the gates working. People physically show up, so who is at the wheels shows how things will turn out. The stones are seen quietly afterward, not solved.
- Watch for: completion should not erase the ending's cost; skipping difficulty needs something worth watching and doing in its place; a storm as a boss is unproven as fun.

- Agreed: if Eben has stopped waiting, they go to the dam in the storm to open every gate and drain the valley. It sounds like Eben only if they believe nobody will get hurt. The flood below is the danger they have not seen.
- If Eben is willing to wait, they help instead.
- Agreed: Davy and his flock are below the dam, on the river flats where the last grass is. Eben does not know this. Perhaps travelers on the road as well.
- The player must know people are down there, by seeing them and not by being told. Suggestion: from the dam wall you see the flock and a small figure waving, and a dog barks at the first thunder.
- Suggestion: the flats are a place the player has already been (Davy teaches the sling there in Act 2), so the danger is to a known place.
- Suggestion: Abby, courting Davy, has a reason to head to the dam and meet Eben.
- Avoid: Mr. Lott's wagons below (muddies his ending) and Amos (too neat).
- Agreed: the player reaches Eben before the gates open. The scene shows what is already settled, not a last-minute persuasion.
- Agreed: if Eben has given up, they cannot be stopped at that point.
- Suggestion: the player does not fight them. Instead they reach the dam bell to warn the flats (the sling rings it, from Davy). Davy gets his flock up the bank, the gates open and the valley gets its land, with damage done and the people who trusted the player watching.
- Suggestion: the earlier acts must make Eben's decision visibly forming (the second dismissal, what Weller did), so the player finds out what they had already done and does not feel they failed here.

### Act 4 road
- Suggestion: a short trip back across known ground, changed by rain. The gullies from Acts 1 and 2 are rivers, and new shallows open. Waders (already in the design doc as Pete's reward) cross the shallows.
- Suggestion: Mr. Weller sends the player to see whether the gates still work, since they have not been worked in years.
- Agreed: different trust opens different ways into the dam, and the ways can be entangled, with each route made from more than one person's help.
- Suggestion: each person gives one thing, and a route needs several. Examples: Pete the boat, Jonas the old drain tunnel, Adah the old path and a guide, Abby the key to the side door, Davy a way across the flats. The spillway climb is always open, the longest and most dangerous.
- Watch for: only four or five gifts, since each route is a hand-built stretch; one route always open; a needed gift always visible on screen.
- Keep the road to a few minutes of play, mostly crossing and choosing. The dam is the long part.
- Agreed: the player gets waders from Pete at the end of Act 2, so Act 3's flooded church can use them and Act 4 can twist them.
- Suggestion: waders let you walk through shallow standing water, slower, with deep water still blocking. In Act 4 the shallows move with the rain and push you back, so you hold the staff's brace to anchor against the current.
- Suggestion: the boat is a moving platform, not a vehicle system. Pete rows, and you push off posts and wreckage with the staff, hook buoys and drifting timber to steer, and hold the lantern up. In Act 2 it is calm and slow, to reach the steeple. In Act 4 the same boat crosses the reservoir in a storm.

## Open

### The center
- The one in the grave: their name, and the few things the player learns about them.
- What happens at the stones in Act 4, and what the player can do there.
- Does the design doc's healing river (Ezekiel 47) still belong at the center, or only in the rain and the ending?

### People
- **Amos:** why come back? Suggestion: Weller asks, and Amos accepts because someone else would draw it carelessly. Also whether a valley guide looked after him on the first survey.
- **Amos and the player:** how close, and does it read differently from each side? Suggestion: attached but never stated as father and child.
- **The player's name.** Suggestion: player-chosen, with most people using a role until they trust you.
- **Weller:** the one private truth under his varying answers. Suggestion: he knows it is not a bargain for all of them, and needs it to be. Possible memory: as a boy he saw people turned away.
- **Weller if Lott wins.** Suggestion: he stays with Mary's grave on land with no water.
- **Valley motives:** love, duty, hope, a running claim. Suggestion: all of these in different people, with some cairns as a tally.
- **Jonas:** bitter because he owes them? Suggestion: he vowed something underground and never paid it (Jonah 2:9, 4).
- **Adah:** want, fear and contradiction. Suggestion: the drought that hurts the town brings her nearer her husband's grave, and she cannot help being glad. She was not alive at the founding, so she has it secondhand.
- Not yet discussed in depth: Abby, Mattie, Lyle, Obie, Pete, Sammy, Davy, Lott.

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
- A ghost town: a third empty settlement and another group of people.
- A "secret heir" tie for the player: not needed.
- Blackmail as the reason Amos returns: too overt.
- A spring as the secret: not enough to keep people bound to the place, and winning it back would make the good ending cheap.

## Conflicts with the design doc

To resolve when `docs/design.md` is updated.

- It, and the summary in `CLAUDE.md`, say the founders pushed the valley people out. The current leaning is that they lived side by side until the dam.
- `CLAUDE.md` says "playable by a 6-year-old", which reads as being able to finish. `docs/design.md` already says "enjoyable at 6". Suggested wording: enjoyable at 6 (exploring, minigames, hooking and collecting), finishable at roughly 8 to 10 and up, with help below that through the assist toggles and the optional companion.
- `docs/design.md` has one level of failure: dying restarts at the room entrance with progress kept. Suggestion: three levels. A slip (fall or water) puts the player back at the screen edge for half a heart. A hit costs hearts, with no regeneration. Death returns to the room entrance or a checkpoint, progress kept, with a sensible minimum of hearts and no free full heal. Water that sweeps the player away in the Act 4 storm counts as a slip.

- It includes a ghost town, now dropped, as the home of the scavenger fight and one inscription (Lamentations 5:4).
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

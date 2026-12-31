# How to design a job worth learning

A hunter is standing on a low bank. Two Dewclaws are about to cross.
The hunter could clear both, pick a fight with just one or slip past
them to the next shelf. **What does choosing this job change about
the next few seconds?** Keep the bank and the patrol fixed while trying
different answers.

Use [Job Designer](../../.claude/skills/job-designer/SKILL.md) as
`$job-designer` in Codex or `/job-designer` in Claude Code. Try
*Develop the Marksman for a first creative review. Show me how I'd hunt
and what I'd learn to do with practice.* For a short route through the
work, see the [design questions](../../.claude/skills/job-designer/references/questions.md),
[Machinist lessons](../../.claude/skills/job-designer/references/preferences.md)
and [playtest checks](../../.claude/skills/job-designer/references/playtest.md).

## How to use the evidence

This is a design study for the studio. [Full-game direction](../studio-direction.md#characters-and-jobs)
and [decided rules](../design/README.md) govern the game. The proposals
and test scenes below are experiments. Developer accounts explain intentions
and revisions in particular games. Player studies can inform a test without
predicting what our players will enjoy. Each section gives a way to challenge
the advice here. Borrow principles and develop original characters, actions,
art and sounds.

## Give the player something specific to control

Hunicke, LeBlanc and Zubek's [MDA framework](https://users.cs.northwestern.edu/~hunicke/pubs/MDA.pdf)
connects rules, the behaviour that emerges during play and the experience
the player has. Blizzard's [early class experiments](https://news.blizzard.com/en-us/article/23529210/diablo-iv-quarterly-updateseptember-2020)
explored changing what a skill could do depending on how the player equipped
it. A choice could take another use of that skill away. That early design is
useful as a tradeoff to study, independent of what shipped.

**Try it here.** Start with a desire such as *I want to be one step ahead
of the pack*. Give the hunter control of one thing, such as a future
landing point. Show the instant a new threat makes the player reconsider
using it. If deploying the wheel always means summoning the crab, try
moving the danger to the hunter's feet. If the choice still never changes,
inspect the cost and timing of swapping.

The [Lost Ark class team](https://www.playlostark.com/en-us/news/articles/guardianknight-class-behind-the-scenes)
describes developing a source of power, a weapon, a period of restraint and
an audible release together. Riot's [account of prototyping a close fighter](https://www.leagueoflegends.com/en-us/news/dev/champion-insights-sett/)
shows why an evocative gesture can be expensive to animate and hard for
other players to interpret. They could still preserve a distinctive attack
rhythm and a reason to rethink positioning.

**Try it here.** Give the mentor a civilian use for the same technique.
A surveyor can mark a cliff without disturbing animals nesting in front of
it. In combat a player could let an arrow take shape behind the first
creature. Draw the instant the harmless thread becomes dangerous. If that
requires a unique victim animation for every species, first try a change
at the bow and a reaction on the one creature struck.

## Spend the first prototype on the uncertain part

[Riot's account of moving a character into a fighting game](https://www.riotgames.com/en/news/dev-illaoi-in-project-l)
describes using a brief and motion studies to establish what to preserve.
The team tried rough models and abilities before expanding production.
In [Blizzard's support character prototypes](https://news.blizzard.com/en-gb/article/24003136/catching-sunlight-prototyping-illaris-abilities-with-the-hero-design-team)
the team reused existing models. Some versions of healing took attention
away from the weapon that was supposed to be central to play. A prototype
can answer what the player has time to notice, even with temporary art.

**Try it here.** Give the first experiment to the part that could make
the whole job fail. For a Marksman, reuse a bank, a moving pair and the
Traveller. Draw one travelling ring and use the existing enemy reaction.
Can the player deliberately spare the front creature twice, with a different
gap the second time? If the ring was hard to follow, try a stronger edge.
If the timing was clear but sparing a creature had no value, change the
encounter or the premise. A more elaborate bow would answer neither question.

For a roster review, compare jobs in that same scene and choose one path
to prove first. Keep a note of each rejected idea and the reason it lost.
A technique that demands too much attention for a core action may be just
right for a deliberate signature. Revisit it when that particular cost
changes.

## Find a place in the roster

Blizzard's [class design overview](https://news.blizzard.com/en-gb/article/21366970/developer-watercooler-battle-for-azeroth-class-design-overview)
links distinct strengths to the encounters that give them value. It also
describes two weak talent choices. Very similar options invite calculation
alone. Extremely specialised options let the encounter dictate the pick.
In [Ghost Ship's co-op design interview](https://www.unrealengine.com/developer-interviews/guns-gold-and-glory-in-the-caverns-of-deep-rock-galactic?lang=en-US),
one player's traversal tool creates an opportunity for another player's
terrain tool. Their emphasis on interdependence is particularly useful
to test against our goal of letting an explorer go alone.

**Try it here.** On the same crossing, time a solo route, then let an ally
help. The ally might bunch a patrol for a sweep or draw a pursuer away
from the landing. Remove that ally and try again. A slower or riskier
crossing can be fine. An unavoidable death or an inaccessible destination
needs investigation. Check whether a second copy of the job can erase the
risk by chaining control or leave its partner with nothing useful to do.

For two jobs that seem similar, hide damage totals and swap their actions
in a description of the encounter. If the hunter still watches the same
cue, stands in the same place and presses at the same time for the same
reason, change the decision before polishing the costumes.
[Five proposals on one bank](#five-proposals-on-one-bank) give a comparison.

## Make the first action useful and the next use interesting

In [four studies of player motivation](https://selfdeterminationtheory.org/wp-content/uploads/2020/10/2006_RyanRigbyPrzybylski_MandE.pdf),
Ryan, Rigby and Przybylski found relationships between enjoyment and
players' sense of choice and competence. Their multiplayer study also
examined connection to others. These associations give us separate
questions to ask about play. They cannot choose a control scheme for us.

Mark Rosewater's [discussion of layered strategic depth](https://magic.wizards.com/en/news/making-magic/lenticular-design-2014-12-15)
explains how a newcomer can use an action successfully while a veteran
sees a reason to wait. In real time there is also a physical cost. The
[World of Warcraft combat team](https://news.blizzard.com/en-us/article/24235745/developer-insight-combat-for-everyone-in-midnight)
identifies abilities routinely fired together, upkeep with no decision
and obscure prerequisites as costs worth questioning. They also recognise
that some players enjoy tracking effects when it is central to the job.

**Try it here.** One Snap should be worth pressing on a lone target. A
practised hunter sees a second shell approaching and chooses whether to
wait. Remove the setup from a proposed combo. If ordinary attacks lose
their purpose, move some payoff into the first action. If two buttons
are always pressed together, try combining them. Keep them separate when
delaying, redirecting or giving one up has a visible advantage.

Andersen and colleagues [tested eight tutorial designs across three games](https://grail.cs.washington.edu/wp-content/uploads/2015/08/andersen2012tio.pdf)
with over 45,000 players. They found substantial benefits in the most
complex game and no significant engagement benefit in the two simpler
games. The sample covers three games, with different mechanics.

**Try it here.** Let the hunter meet the first pair with controls visible.
If the second shell's survival is confusing, show one mentor demonstration
of the reach boundary. Reverse the approach on the next pair and remove the
prompt. A repeated button sequence and a deliberate change of position are
different observations.

## Grow a kit without hiding its appeal

Obsidian's [multiclass design retrospective](https://eternity.obsidian.net/eternity/news/deadfire/pillars-of-eternity-ii-deadfire-update-40---multiclassing-part-ii)
describes an early progression system in which some orders of selection
left characters with uses of spells they had never learned. ArenaNet
[reduced unlock costs](https://www.guildwars2.com/en/news/heads-up-iteration-incoming/)
after a beta with fully unlocked specialisations gave players different
expectations of when they could enjoy them. Both are reasons to test
what the player actually owns between milestones.

**Try it here.** Put the first useful version of the job's choice in the
opening kit. Spend the next points in two orders, buying a new trick or
improving a favourite. Check every intermediate loadout. A refund for an
attack the player skipped is worth zero. Move the trigger to an available
action, show a prerequisite or move the purchase later. Repeat with a
weapon change, an optional reset and the earlier skill left unbound.

The [Hero Talent design goals](https://news.blizzard.com/en-gb/article/24038519/get-an-early-look-at-hero-talents-in-the-war-within)
include deepening existing actions while limiting new inputs. ArenaNet's
[specialisation primer](https://www.guildwars2.com/en/news/specializations-part-one-a-primer/)
explains separating trait choices from automatic attribute gains. In a
[later beta review](https://www.guildwars2.com/en/news/elite-specializations-beta-feedback/)
the team describes an unexpected incentive. A recharge penalty meant to
reward brief use of a mode also discouraged exploring the whole kit.

**Try it here.** For a mastery, change what an old skill can accomplish.
For a fork, give both paths the same obstacle and ask what the hunter
gives up. Try an upgrade in a situation where the base skill used to be
good. A wider attack can pull a patrol the player intended to leave alone.
Compare the same equipment and attributes first. Then try a plausible
specialist build. If only a stat bonus makes a branch attractive, revisit
its action. Keep the [point budget](../design/progression.md#jobs-and-skill-levels)
and [eight active slots](../studio-direction.md#combat-and-growth) visible
as choices accumulate. The [binding studies](../ui/behaviour.md#skills-and-bindings)
leave the final control layout open.

## Make the job legible on a controller

[Microsoft's input guidance](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/107)
separates input speed, duration and simultaneous controls. A different
binding alone may leave the difficult gesture intact. Blizzard's
[account of revising an escape tool](https://news.blizzard.com/en-us/article/24009616/directors-take-a-designers-journey-into-sombras-rework)
illustrates the interaction between mobility, safety, predictability
and the rest of the kit. Our test is against monster pursuit and terrain.
Escaping a dangerous encounter is a [deliberate player freedom](../vision.md#player-fantasy).

**Try it here.** Write down what each thumb is doing as the hunter
steers, jumps, throws and defends. Run the same exchange at the edge of a
platform and with a monster on the destination. Try a tap or an automatic
finish for a frequently held action. Measure accidental recalls, missed
defences and strain separately. Ask whether an easily repeated escape
also makes every risky crossing trivial.

[Riot's clarity guide](https://www.leagueoflegends.com/en-us/news/dev/clarity-in-league/)
connects an identifiable outline to a source of power and gives important
events visual priority. The Diablo IV team's [effects study](https://news.blizzard.com/en-us/article/23746639/diablo-iv-quarterly-updatedecember-2021)
discusses moving the damaging area with an attack. Its [audio study](https://news.blizzard.com/en-us/article/23731236/diablo-iv-quarterly-updateoctober-2021)
explains variation and limiting overlapping sounds during busy fights.

**Try it here.** Use the same input trace for gameplay, art and audio.
Can a player tell which creature is still dangerous at 640 × 360? Watch
once muted, then listen with the full party fighting. Separate the sound
of a machine unfolding from the blow it lands. On a miss, the first
still happens. Keep an enemy warning audible through the largest skill.
Recheck in the actual game after the standalone listening review.

## Separate learning, preference and power

Riot tracks [how many players try a character and how much they play them](https://www.leagueoflegends.com/en-sg/news/dev/champ-popularity-mixing-math-art/)
separately. Its [account of balancing new characters](https://www.leagueoflegends.com/en-us/news/dev/dev-balancing-new-champions/)
describes risks in reacting to early results while players are still
learning. Stafford and colleagues' [longitudinal analysis of an online game](https://eprints.whiterose.ac.uk/id/eprint/118051/1/CogSci17.pdf)
also found persistent differences in starting performance. Their analysis
of frequent players is observational and cannot tell us why a casual
hunter stopped after one session.

**Try it here.** Give the same player two chances at the same encounter,
then a changed approach. Record what worked without help, whether they
chose it again when free to do something else and what they changed.
Alternate which kit comes first across players. With a permanent job
choice, repeated use by an invested character can reflect the cost of
switching. Offer matched mentor loans to see which the player elects to
retry. Keep experienced and first-time players separate. Pair the counts
with the player's explanation.

For an example of the trap, the [Machinist hunt study](game-balance.md#machinist-hunting-trial)
held the kit fixed and changed patrol density. One script found no double
catches with the opening kit in Pair and 258 in Trio across nine ten-minute
runs apiece. A different approach could catch both in Pair. Before changing
a class, check whether the encounter offers its choice and whether the test
actually tries it. No simulation can report that a player enjoyed the hunt.

## Five proposals on one bank

These are paper tests derived from the Adventurer's Codex family studies
and the later Machinist prototype. Only the Machinist has evidence in the
linked hunting study. Names, other kits and this shared encounter are
working ideas. Aim the camera so the bank, one shelf and both patrols are
visible. Let one shell move past the other. A third creature on the shelf
makes a detour attractive. Change one condition on the second pass.

| Family | What the player watches | A decision to look for | Change that could reverse it |
|---|---|---|---|
| Vanguard | The moment a frontal blow fills the glass in the boots | Spend the stored weight on an extra hit or keep it to stop a rush | A second enemy approaches from behind |
| Aethermancer | Where a falling bead opens and leaves scales | Hatch early to start the next spell above the pack or let it hit the bank | Move the high target down to join the group |
| Marksman | When a harmless thread clears the nearer shell | Form the arrow beyond it or fire immediately at the nearest threat | The nearer shell is already chasing a friend |
| Shadowblade | The distance between a creature and its pinned shadow | Stay to cut the shadow or follow the creature up the bank | A ground attack threatens the pin |
| Machinist | A landing mark and the closing pack | Swap away from a blow or spend the wheel on a remote crab | The hunter needs to leave before the next bite |

**The closest overlap is worth testing first.** Both the Marksman and
the Aethermancer could become *release a travelling light at just the right
time*. Let the player move after releasing it. The Marksman should care
which creature was spared on this shot. The Aethermancer should care
where the next spell can start. If both only care where the first hit
landed, revise one before commissioning effects.

## When does the crab earn the wheel?

We tested one design claim on the moving Trio patrol. If spending the
wheel on a remote Grand Assembly buys freedom to leave, **change when
the hunter walks away**. Keep the kit, pull and motion identical between
the two attacks. Give the claw time for a second bite.

| Follow the same grenade pull with… | Stay nearby | Start walking away just after the next press |
|---|---|---|
| Two Snap Shut presses | 3 defeated, wheel saved | 1 defeated, wheel saved |
| Wheel throw and remote Grand Assembly | 3 defeated, wheel consumed | 3 defeated, wheel consumed |

These are counts per attempt. All four cases ended at 100 HP. Each
result repeated at seven nearby patrol timings. Swapping onto the pack
instead cost 10 HP at all seven. There was no follow-up attack in that
control. To learn why a hunter would **save** the wheel, use the falling
press and a clear destination in Escape. The two scenes let opposite
decisions pay off. A player still needs to judge whether leaving early
is worth the mana and the lost escape.

**Reproduction.** We sent simulation commands to the full rank I kit in
`0e4dc8f`. Start a fresh Trio trial. Run 165 through 195 updates before
the throw in increments of five, moving right for only the last 58.
At 60 updates per second, count the lob as tick 0. Move right on 1–8,
burst on 21, then press Snap on 28 and 61 or throw the wheel on 28 and
hold Assembly on 46–59. In the retreat cases move left on 29–64. For the
swap control stay still and press wheel on 28 and 46. All other inputs
are neutral. Read kills and HP after tick 105. These are scripted cases,
independent of the longer pacing test. See the [archived build instructions](../../.claude/skills/job-designer/references/playtest.md#recover-the-trial-from-local-history).

For a specialisation, compare the [fifteen branch trials](../../.claude/skills/job-designer/references/roster.md#branches-and-forks)
from the Codex. For the next job, use the [worked review and checks](../../.claude/skills/job-designer/references/playtest.md).
For a dispute about one move, see [attack feel](attack-feel.md). For numbers,
see [combat and game balance](game-balance.md).

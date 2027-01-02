# Vanguard · Drop the Keel

Can a second attacker change where you spend a catch? Try **2 · Flank**
twice. Use **C** to move only the rear starting position. A double cut
concentrates the stored weight on one creature. A heavy slam sends it along
the ground in both directions.

Run `go run ./spikes/drop-the-keel` from the repository root for the original
standalone trial. It lends the rank I kit on a copy of Reedbank Trail.
It starts with all six skills. There are no saves, equipment changes, party
members, boss fights or job unlocks. The encounters, prices, timings and
controls are playtest proposals.

For the [same trial in the game](../../internal/vanguard), run
`make vanguard` or press **Space** or **ZR** on the Character page.
The trial uses your [chosen appearance](../../README.md#customise-your-traveller).
**Tab** or **Back** pauses.
Press **Esc** or the right face button while paused to return to the
Character page. The loan and its tally stay in the trial.

## First minute

1. **Catch.** Press **Enter** or watch once with **E**. Tap **G** when
   the bar reaches the white notch. Two diamonds light up at the boots.
   Hold **Down** and tap **L** on the ground to cut twice.
2. **Flank.** Catch the first blow. Choose **Down + L** or **Down + U**.
   Press **C** and repeat. Try jumping past the second attack with the
   opening kit.
3. **Ward.** Catch once, then try **Down + I**. Each bolt on the floating
   plate pays for one frontal block. Walk away or turn while it protects
   the side you chose.
4. **Banks.** Jump toward the first raised bank and tap **K** while rising.
   The thrust travels in the air. Cut on landing or turn and leap back.
5. **Hunt.** The pier has three ordinary Dewclaws. Follow the bank to
   the bridge to mix in a Tough. Watch for brass ends on the warning bar.
   Free swings still hurt a Tough while its claw is raised. A skill can
   interrupt it. Guard, jump or step out of reach to avoid the blow.

Movement or combat input also begins a drill. The demonstrations use the
same buttons and collisions as manual play. They return to the start.
**Tab** pauses and shows the tally. A defeat restarts the encounter with
the tally intact. Selecting a drill, retrying, watching a demo, changing
kits or changing the rear timing starts a fresh tally.

| Action | Keyboard | Standard controller |
| --- | --- | --- |
| Move, jump | A / D or arrows, Space | Stick or D-pad, bottom face |
| Free swing, repeat while held | J | Left face |
| Guard | G | Right shoulder |
| Keel Cut, Lift Step | L, K | Top face, right face |
| Breakwater, Deadweight | I, U | Left trigger + right face, left trigger + top face |
| Spend stored weight | Hold S or Down with a skill | Hold down on stick or D-pad with a skill |
| Begin or retry | Enter, R | Start |
| Choose drill, watch | 1–5, E | Left shoulder to cycle, right stick click |
| Opening or full kit, rear timing | F, C | D-pad up, left stick click |
| Pause and guide | Tab, P or Esc | Back |
| Mute, music, effects level | M, B, V | Keyboard shortcuts |

## Kit and commitment

The loan has 100 HP, 60 MP and one point of mana recovery per 15 ticks.
The three guard drills start at 45 MP so a refund is visible. At 60 ticks
per second the press is tick zero. The first 14 ticks of guard can catch
one frontal hit. Holding for up to a second extends the block. You can
interrupt a free swing to guard or to spend the catch. Paid skills must
finish. Movement, light skills and jumping keep the weight for up to
three seconds. A refused cast keeps the weight and costs no MP.

| Move | MP | Cooldown | Light action | Stored weight |
| --- | ---: | ---: | --- | --- |
| Keel Cut | 4 | None | 15 to up to three targets at tick 8 | Another 15 at tick 18 if the original nearest victim is still in reach |
| Lift Step | 5 | 5 s | Thrust up to 72 px, 11 once each to two targets | Plant the boots and hit for 15 at tick 5 |
| Breakwater | 8 | 9 s | One frontal block over two seconds | Two blocks in the same window |
| Deadweight | 14 | 25 s | 26 at tick 14 along 112 px of connected floor, up to four targets | Also strike behind, up to four more |

The opening kit has the first three moves. Full adds Deadweight and two
passives. **Equal Pressure** returns up to 2 MP on a catch once per four
seconds. A catch at full MP banks the weight and leaves the refund ready.
**Feather Edge** takes up to five ticks off a free swing when
you reverse after hitting on the move. Watch the third enemy in **Hunt**
with each kit. The return cut starts on tick 227 with Feather Edge and
232 without it.

## What the scripts found

Run `go test -count=1 -v -run 'TestFlankDecision|TestHuntPacing' ./internal/vanguard/trial`.
For the rendering and audio tests on a headless Linux machine use
`xvfb-run -a go test -count=1 ./internal/sim ./internal/vanguard/... ./spikes/drop-the-keel/...`.

[Flank](../../internal/vanguard/trial/trial_test.go) uses the same guard at tick 80 and spends on
tick 102. At tick 140, the double cut leaves the front Tough at 50 HP and
the hunter at 52 MP. The slam leaves the Tough at 54 HP and the hunter at
42 MP. Against the close rear claw the cut costs 10 HP. The slam leaves
the hunter untouched and the rear claw at 4 HP. Against the late arrival
both avoid damage and neither reaches the rear claw. The cheaper cut now
has the advantage.

[The hunt script](../../internal/vanguard/trial/hunt_test.go) follows the nearest living shell
on one stretch for ten minutes per run. Each row totals three runs with
skill inputs every 24, 30 or 36 ticks. The held swing repeats on its own
clock. Each restart puts the script back on the measured stretch. No
healing is added. Empty time counts ticks with all local shells awaiting
respawn. These are deterministic comparisons of input strategies.

| Stretch and tactic | Kills | Catches | Damage taken | Defeats | Empty |
| --- | ---: | ---: | ---: | ---: | ---: |
| Pier, hold free swing | 819 | 0 | 0 | 0 | 35.0% |
| Pier, opening or full, wait for guards | 771 | 103 | 120 | 0 | 33.5% |
| Bridge, hold free swing | 657 | 0 | 9300 | 93 | 3.8% |
| Bridge, repeat Keel Cut | 729 | 0 | 1310 | 12 | 4.6% |
| Bridge, opening, wait for guards | 635 | 470 | 935 | 8 | 6.1% |
| Bridge, full, wait for guards | 652 | 474 | 1060 | 10 | 6.2% |
| Bridge, catch the Tough and release J | 712 | 258 | 810 | 7 | 5.2% |
| Bridge, catch the Tough and keep holding J | 718 | 264 | 1550 | 14 | 4.6% |

Ordinary hunting stays simple. On the bridge, selective guards made the
free swing much safer. Keel Cut cleared fastest there with 27 fallbacks
to a basic swing for mana. The waiting strategies also use Lift Step to
close distance, so their differences from the others include movement.
A player's ability to read the second attacker and the comfort of the
controller chords still need hands-on review.

## Private browser playtest

Build with `python3 spikes/drop-the-keel/offline.py /tmp/Vanguard-Reedbank.html`.
The optional `--portrait /path/to/vanguard.png` includes the local Codex
study on the download page. Keep the generated HTML outside the checkout.
Open the saved file in desktop Chrome. It contains the Go runtime, game,
art, field sounds and Reedbank track. The shared player uses 48 kHz Web
Audio and the native game's 44.1 kHz clock. The Vanguard effects are
synthesised once at load. Only confirmed contacts trigger a sword impact.

Press **B** to listen without the score. In **Catch**, tap **J** right
away to hear the sword pass through empty air, then swing again with
the claw in reach. Guard during the wind-up to cut the rush short.
Press **E** to hear the loaded cut. Its shorter return starts five
ticks before the second contact. Lift Step has a faster pass and one
steel response even when it crosses two shells. Deadweight leaves a
short gap before the ground strike. Each stroke cycles through three
takes.

The [Grand Assembly comparison](../snap-shut/sounds/README.md#grand-assembly)
sets the reference for weight. Listen for air moving past the edge
after a miss. On a hit, the high scrape gives way to a lower vibration
that carries through the recoil and dies away before the next cut.
The [mixer test](../../internal/vanguard/sound_test.go) checks those moments at playtest volume.
All blade sounds come from the [Vanguard generators](../../internal/vanguard/foley/).

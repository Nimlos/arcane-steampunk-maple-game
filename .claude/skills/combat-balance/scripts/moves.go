//go:build combatstudy

// Command moves compares ideal hit breakpoints with two real combat study rooms.
// It uses the game's own tuning checks, attribute math and simulation.
package main

import (
	"flag"
	"fmt"
	"os"
	"text/tabwriter"

	"arcanesteampunk/internal/inventory"
	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
	study "arcanesteampunk/spikes/02-combat"
)

const horizon = 3 * sim.TicksPerSecond

// A press at tick 0 can connect at Impact. The next swing can start on
// HitRecovery, measured from that same press. Assume every hit is affordable.
func ideal(hp int, b sim.SkillBody) (hits, lethalTick int) {
	hits = 1 + (hp-1)/b.Damage
	return hits, b.Impact + (hits-1)*b.HitRecovery
}

type outcome struct {
	casts, early, dry, misses, firstTargets, kills, contacts, mp int
	firstKO, paidToKO, end                                       int
	stop                                                         string
}

type build struct {
	strength int
	gear     sim.Gear
}

func loanRing() (sim.Gear, error) {
	for _, s := range inventory.Live().Stacks(inventory.Gear) {
		if s.Name == inventory.LiveRingName && s.Wearable && s.Loan {
			return sim.Gear{Attack: s.Attack, Defence: s.Defence}, nil
		}
	}
	return sim.Gear{}, fmt.Errorf("no wearable %s on loan in the current playtest", inventory.LiveRingName)
}

func round(t tuning.Tuning, ground *level.Map, room study.Setup, skill sim.Skill, kit build) (*study.Round, error) {
	// Basic uses the Heavy room and sends only the free attack.
	move := study.Heavy
	if skill == sim.Sweep {
		move = study.Palm
	}
	r := study.New(t, ground, move, room)
	r.World.SetGear(kit.gear, sim.Gear{})
	r.World.Progress.AttributePoints = sim.Level1AttributePoints
	if err := r.World.SpendAttributes(sim.Allocation{sim.Strength: kit.strength}); err != nil {
		return nil, err
	}
	return r, nil
}

type pattern struct {
	move sim.Skill
	once bool // Follow the opening skill with basic attacks only.
}

func (p pattern) String() string {
	if p.once {
		return p.move.String() + " then basic"
	}
	return p.move.String()
}

// Replay fresh taps. Record a denial only when the swing was otherwise ready.
// Stop before any enemy can respawn, even for custom tuning.
func replay(r *study.Round, taps pattern, every int) outcome {
	w := r.World
	o := outcome{firstKO: -1, paidToKO: -1, firstTargets: -1, stop: "timeout"}
	spent := 0
	for tick := range horizon {
		c := sim.Command{}
		if tick%every == 0 {
			c.Skill = taps.move != sim.NoSkill && (!taps.once || tick == 0)
			c.Attack = !c.Skill
			switch {
			case !w.SwingRecovered():
				o.early++
			case c.Skill && !w.SkillAffordable():
				o.dry++
			default:
				o.casts++
				if c.Skill {
					spent += w.SkillBody(taps.move).MPCost
				}
			}
		}
		r.Step(c)
		if w.AttackPhase() == sim.AttackImpact {
			n := len(w.Player.Swing.Hits)
			if o.firstTargets < 0 {
				o.firstTargets = n
			}
			if n == 0 {
				o.misses++
			}
		}
		if w.Kills > 0 && o.firstKO < 0 {
			o.firstKO, o.paidToKO = tick, spent
		}
		o.end = tick
		if w.Defeats > 0 || w.Respawns > 0 {
			o.stop = "player reset"
			break
		}
		if w.Kills == len(w.Monsters) {
			o.stop = "clear"
			break
		}
		respawning := false
		for _, m := range w.Monsters {
			if m.Removed && m.RespawnIn <= 1 {
				respawning = true
				break
			}
		}
		if respawning {
			o.stop = "respawn due"
			break
		}
	}
	o.kills, o.contacts, o.mp = w.Kills, w.Hits, w.Player.MP
	return o
}

func show(n int) string {
	if n < 0 {
		return "-"
	}
	return fmt.Sprint(n)
}

func report(t tuning.Tuning, ground *level.Map, kit build, every int) error {
	output := tabwriter.NewWriter(os.Stdout, 0, 4, 2, ' ', 0)
	skills := []sim.Skill{sim.NoSkill, sim.HeavyStrike, sim.Sweep}
	fmt.Fprintf(output, "Level 1, +%d Strength, gear %+d Attack / %+d Defence, %d ticks/s, %d MP, natural recovery up to %.2f MP/s\n", kit.strength, kit.gear.Attack, kit.gear.Defence, sim.TicksPerSecond, t.Player.MaxMP, float64(sim.TicksPerSecond)/float64(t.Player.MPRecoveryTicks))
	fmt.Fprintln(output, "Ideal single target, uninterrupted hits with sufficient mana. Each pair is hits / lethal tick.")
	fmt.Fprintf(output, "Move\tDamage\tMP/cast\tHit cycle\tRaw DPS\tMP/s spent\tOrdinary (%d HP)\tTough (%d HP)\n", t.Monsters.Ordinary.HP, t.Monsters.Tough.HP)
	for _, sk := range skills {
		r, err := round(t, ground, study.Duel, sk, kit)
		if err != nil {
			return err
		}
		b := r.World.SkillBody(sk)
		rate := float64(sim.TicksPerSecond) / float64(b.HitRecovery)
		a, at := ideal(t.Monsters.Ordinary.HP, b)
		h, ht := ideal(t.Monsters.Tough.HP, b)
		fmt.Fprintf(output, "%s\t%d\t%d\t%d ticks\t%.2f\t%.2f\t%d / %d\t%d / %d\n", sk, b.Damage, b.MPCost, b.HitRecovery, rate*float64(b.Damage), rate*float64(b.MPCost), a, at, h, ht)
	}
	fmt.Fprintf(output, "\nStanding taps every %d ticks from tick 0 through %d at most. A dash means no event.\n", every, horizon-1)
	fmt.Fprintln(output, "Room\tPattern\tStarts\tEarly\tLow MP\tMisses\tFirst targets\tFirst KO tick\tMP paid to KO\tKills\tHits taken\tMP left\tEnd tick\tReason")
	patterns := []pattern{
		{move: sim.NoSkill}, {move: sim.HeavyStrike}, {move: sim.Sweep},
		{move: sim.HeavyStrike, once: true}, {move: sim.Sweep, once: true},
	}
	for _, room := range []study.Setup{study.Duel, study.Lineup} {
		for _, taps := range patterns {
			r, err := round(t, ground, room, taps.move, kit)
			if err != nil {
				return err
			}
			o := replay(r, taps, every)
			fmt.Fprintf(output, "%s\t%s\t%d\t%d\t%d\t%d\t%s\t%s\t%s\t%d\t%d\t%d\t%d\t%s\n",
				room, taps, o.casts, o.early, o.dry, o.misses, show(o.firstTargets), show(o.firstKO),
				show(o.paidToKO), o.kills, o.contacts, o.mp, o.end, o.stop)
		}
	}
	return output.Flush()
}

func run() error {
	strength := flag.Int("strength", 0, "level 1 points spent on Strength")
	ring := flag.Bool("ring", false, "apply the playtest loan ring from the expedition")
	every := flag.Int("every", 24, "fixed interval in ticks between fresh taps (minimum 2)")
	compare := flag.String("compare", "", "also test this complete tuning JSON file")
	flag.Parse()
	if flag.NArg() != 0 || *strength < 0 || *strength > sim.Level1AttributePoints || *every < 2 {
		return fmt.Errorf("expected -strength 0..%d, -every >= 2 and optional -ring and -compare FILE", sim.Level1AttributePoints)
	}
	base, err := tuning.Default()
	if err != nil {
		return err
	}
	ground, err := level.Default()
	if err != nil {
		return err
	}
	kit := build{strength: *strength}
	if *ring {
		kit.gear, err = loanRing()
		if err != nil {
			return err
		}
	}
	fmt.Println("Embedded tuning")
	if err := report(base, ground, kit, *every); err != nil {
		return err
	}
	if *compare != "" {
		candidate, err := tuning.LoadFile(*compare)
		if err != nil {
			return err
		}
		fmt.Println("\nCandidate", *compare)
		return report(candidate, ground, kit, *every)
	}
	return nil
}

func main() {
	if err := run(); err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
}

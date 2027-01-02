package foley

import (
	"math"
	"math/rand/v2"
)

// Swing draws the full width of the blade through the turn on tick eight.
// Drain the loaded stroke sooner to clear the lift into its second cut.
func Swing(take int, heavy bool) []float64 {
	if heavy {
		return bladeAir(take, 8, 252, .91, 1, 77)
	}
	return bladeAir(take, 8, 350, 1, .9, 126)
}

// Return is already in motion five ticks before the second contact.
func Return(take int) []float64 {
	return bladeAir(take, 5, 245, .88, 1.15, 149)
}

// Thrust leads with the point. Planting exposes more of the blade's face.
func Thrust(take int, heavy bool) []float64 {
	if heavy {
		return bladeAir(take, 5, 280, .95, .77, 75)
	}
	return bladeAir(take, 3, 259, 1.08, .64, 140)
}

// The blade moving through air, heard even on a complete miss. Takes 0–2 are mono at 48 kHz.
func bladeAir(take, ticks, length int, pitch, breadth float64, seed uint64) []float64 {
	rng := rand.New(rand.NewPCG(seed, uint64(take)))
	pitch *= [...]float64{1, .96, 1.035}[take]
	edge := float64(ticks) * 1000 / 60
	crest := edge - min(20, .27*edge) + [...]float64{0, -2, 2}[take]
	end := float64(length)
	out := make([]float64, length*keelRate/1000)
	var deep, chest, throat, roar, sides, rush keelBand
	var tip, streak, tear, steel, split, tooth, mouth, handle, threads keelBand
	var flake, wire, bevel, bright keelBand
	var bevelPhase, tipPhase float64
	var phase, bodyPhase, spine, edgePhase, bend float64
	var slip, soft, soft2, dc, bias float64

	// A return is already loaded. A thrust spends more of the stroke on edge.
	drop := keelRamp(breadth, 1, 1.15)
	tipFirst := 1 - keelRamp(breadth, .64, .90)
	for i := range out {
		t := float64(i) * 1000 / keelRate
		// The grip leans back under the load, then the broad face rolls across.
		pull := keelWindow(t, 0, .254*crest, .65*crest) * (1 - drop)
		drive := keelRamp(t, .51*crest, .90*crest)
		roll := keelRamp(t, .78*crest, edge+(.56-.27*drop)*(end-edge))
		pass := keelRamp(t, edge+20, end+8)
		near := keelWindow(t, .41*crest, crest, edge+27)
		cross := keelWindow(t, edge-19, edge+4, edge+37)
		start := keelRamp(t, 0, min(20, .47*crest))
		decay := keelRamp(t, edge+.36*(end-edge), end)
		pullback := keelRamp(t, .06*crest, .575*crest)
		air := 2*rng.Float64() - 1
		grit := 2*rng.Float64() - 1
		smoke := 2*rng.Float64() - 1
		dust := 2*rng.Float64() - 1

		// The leading vortex pushes close, then tumbles behind the edge.
		slip += .007 * (air - slip)
		hz := pitch * (148 - 58*pull + 21*drive - 78*roll - 22*pass + 54*drop*(1-drive))
		bass := deep.filter(air, hz, 3.8)
		rumble := chest.filter(grit, hz*.82, 1.85)
		phase += 2 * math.Pi * hz * (1 + 2.2*slip + .097*rumble) / keelRate
		pressure := .52*bass + .35*rumble + .99*math.Sin(phase+.27*bass)

		// Two sheets of air tear away at different speeds, driven by the same vortices.
		shape := pitch * (570 - 286*pull + 130*drive - 430*roll - 130*pass + 388*drop*(1-drive))
		call := throat.filter(smoke, shape, 6.1)
		wall := roar.filter(dust, shape*.64, 3.8)
		drag := sides.filter(grit, shape*1.54, 3.65)
		gust := rush.filter(air, shape*2.08, 1.94)
		bodyPhase += 2 * math.Pi * shape * .68 * (1 + 1.45*slip + .082*wall) / keelRate
		speed := math.Sin(bodyPhase + .11*drag + .18*wall)
		body := (.44*call + .51*wall + .196*drag + .154*gust + .738*speed) * (1 + .13*pressure)

		// Steel whistles under tension, briefly exposed as the edge turns past.
		flight := keelRamp(t, .73*crest, edge+.8*(end-edge))
		strain := pitch * (1.05 - .28*pull + .145*drive - .44*flight - .18*pass)
		groan := tooth.filter(dust, pitch*(621-298*pull+300*drive-606*flight-155*pass), 19)
		catch := mouth.filter(grit, 1017*strain, 17)
		lip := tip.filter(smoke, shape*1.93, 6)
		veil := streak.filter(grit, 2160*strain, 1.4)
		rasp := tear.filter(air, 3160*strain, 9)
		blade := steel.filter(dust, 641*strain, 21) + .76*split.filter(smoke, 1823*strain, 31)
		cut := (.149*lip + .182*veil + .06*rasp + .214*blade + .195*catch + .457*groan) * (1 + .09*call)

		// Leather and the steel tang strain in the grip at the start of the pull.
		creak := handle.filter(air, pitch*(378+680*pullback), 9)
		shred := threads.filter(smoke, pitch*(670+1240*pullback), 3.7)
		spine += 2 * math.Pi * 635 * (1 + .18*slip - .19*flight) / keelRate
		edgePhase += 2 * math.Pi * 1738 * (1 + .173*slip - .39*flight) / keelRate
		bend += 2 * math.Pi * pitch * (307 + 565*pullback) * (1 + 1.09*slip) / keelRate
		bind := (.72*creak + .47*shred + 1.23*math.Sin(bend+.16*shred)) * pull
		ring := .38*math.Sin(spine+.24*pressure) + .288*math.Sin(edgePhase+.16*lip)

		// Duck the thinner edge at contact. Keep the pressure moving through it.
		force := (.127 + .534*pull + .707*drive + .679*near - .135*pass + .56*drop*(1-drive)) * start * (1 - decay)
		broad := (pressure*(.63+.58*breadth) + body) * (1 - .22*cross)
		fine := (cut + ring) * (.63 + .407*near + .36*tipFirst) * (1 - .56*cross)

		// As the edge turns, the steel flexes in two modes. Each bends past
		// a nearby band of rougher, air-driven vibration.
		spin := keelRamp(t, .31*crest, .84*crest)
		point := keelRamp(t, .99*crest, edge+.81*(end-edge))
		skid := pitch * (.989 + .058*spin - .215*point - .15*pass)
		bite := flake.filter(dust, 1864*skid, 75)
		sheen := wire.filter(air, 2440*skid, 96)
		scratch := bevel.filter(grit, 3287*skid, 71)
		spit := bright.filter(smoke, 4713*skid, 7)
		bevelPhase += 2 * math.Pi * 2365 * skid * (1 + .099*slip) / keelRate
		tipPhase += 2 * math.Pi * 3287 * skid * (1 + .063*slip) / keelRate
		sing := .328*math.Sin(bevelPhase+.423*bite) + .398*math.Sin(tipPhase+.31*scratch)
		rip := .263*bite + .284*sheen + .284*scratch + .363*spit
		skim := keelWindow(t, .365*crest, .89*crest, edge+17)
		trail := keelWindow(t, .55*crest, edge+.24*(end-edge), end)
		passBy := (sing + rip) * (1.18*skim + .695*trail) * (1 - .41*cross)

		x := broad + bind + fine
		soft += .20 * (x - soft)
		soft2 += .315 * (soft - soft2)
		dc += .0052 * (soft2 - dc)
		driven := .627 * math.Tanh(.477*force*(soft2-dc))
		// Let the steel through above the air's rolloff, using space left at the peaks.
		driven += .114 * math.Tanh(1.2*passBy) * start * (1 - decay) * (1 - 2.48*driven*driven)
		bias += .0015 * (driven - bias)
		out[i] = .99 * (driven - bias) * min(1, float64(len(out)-1-i)/576)
	}
	return out
}

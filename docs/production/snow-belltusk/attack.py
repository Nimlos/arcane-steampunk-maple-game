"""Snow Plough. Fade the entire voice if the lowered head lifts early."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 831947, plank, grit)
    # A closed-mouth grunt breaks into a short, rough snort.
    for harmonic, gain in ((1, .14), (2, .11), (3, .15), (7, .045)):
        g.ring(0, 310, 142*harmonic, 98*harmonic, gain, 38, 1.65)
    g.air(0, 345, 490, 301, .13, .43, 4)
    g.air(155, 221, 1100, 620, .078, .22, 2)

    # Forefeet load the crust, then the hind pair kick off at commitment.
    for ms, force in ((86, .59), (262, .77), (500, 1), (604, .82)):
        g.grain(ms, 117, grit, .77*force, g.roll(.76, 1.1), g.roll(2, 22), 3100)
        g.grain(ms, 42, plank, .21*force, .84, 5, 930)
        g.ring(ms, 95, 296, 201, .16*force)
    g.air(500, 205, 230, 465, .15, .81)

    # The tusks roll snow ahead of the chest, trailing loose powder.
    g.ring(700, 241, 147, 92, .3, 5)
    g.air(700, 480, 370, 181, .28, .17, 1.8)
    for ms, speed, gain in ((700, .56, .88), (758, .74, .6), (866, .93, .3)):
        g.grain(ms, 261, grit, gain, speed, g.roll(3, 29), 2200, 7)
    g.air(723, 450, 1600, 495, .105, .31)
    return g.finish()

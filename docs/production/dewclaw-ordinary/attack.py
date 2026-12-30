"""Bubble Nip. Fade the entire voice if the crab breaks off the warning."""

from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 63241, plank, grit)

    # The bead flattens. Air draws through a narrowing gap in little gulps.
    g.ring(0, 170, 415, 221, .26, 4)
    g.air(0, 304, 810, 316, .14, .29, 3)
    g.air(173, 492, 360, 1320, .13, .78, 4)
    g.grain(362, 291, grit, .41, -.58, 174, 2450, 155)
    for ms, hz in ((62, 278), (248, 333), (392, 370), (499, 443), (574, 505)):
        gulp = ms + g.roll(-11, 11)
        g.ring(gulp, 103, hz, hz * 1.86, .17, 7)
        g.air(gulp, 87, hz * 2, hz * 3, .075, .38, 6)

    # Leave a breath before the tips meet. The pincer clicks even on a miss.
    g.grain(700, 68, plank, .44, 1.72, 4, 4200, .4)
    g.ring(700, 46, 2180, 1660, .12, .5)
    g.ring(700, 159, 391, 210, .34, 1)
    g.ring(704, 132, 192, 522, .51, 4)
    g.air(705, 148, 630, 1610, .18, .16, 3)

    # Smaller droplets follow the bead back up.
    for ms, hz, force in ((789, 490, .19), (844, 697, .13), (965, 587, .08)):
        drop = ms + g.roll(-12, 12)
        g.ring(drop, 74, hz, hz * 2.2, force, 2)
        g.air(drop, 49, hz, hz * 3, force * .46, .22)
    return g.finish()

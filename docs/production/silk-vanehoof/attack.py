"""Ribbon Lash. Fade the whole cue on interruption. The hoof stamps even on a miss."""

from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 83179, plank, grit)
    # Shift weight in place as the ribbon loops up and back.
    g.grain(0, 173, grit, .43, .76, 8, 1250, 12)
    g.grain(71, 84, plank, .17, .87, 3, 780, 5)
    g.ring(71, 109, 279, 216, .10, 4)
    g.air(45, 296, 490, 1630, .068, .54, 2.4)
    g.air(239, 252, 1630, 610, .086, .47, 2.1)
    g.grain(277, 183, grit, .20, -.86, 169, 2700, 68)
    # Uncoil. The silk edge speeds up as the broad rush falls in pitch.
    g.air(500, 247, 695, 220, .16, .60)
    g.air(510, 190, 900, 3430, .066, .81, 2)
    g.air(700, 43, 3030, 920, .19, .06)
    g.air(700, 85, 1150, 380, .17, .07)
    g.grain(700, 135, plank, .32, .72, 4, 850)
    g.ring(700, 217, 139, 94, .35, 3)
    g.ring(700, 148, 322, 218, .24, 2)
    # Loose folds flutter down after the snap.
    g.air(746, 142, 1650, 820, .061, .31)
    g.air(852, 260, 850, 330, .034, .33)
    return g.finish()

"""Fit Gravity Grenade III's arc and early contraction to live inputs."""
import math

from trial_pcm import MS, read, write


def prepare(grenade, out):
    # The unsuffixed clips in study III are the approved revision. The
    # "-v2" clips belong to the previous side of the listening comparison.
    pcm = read(grenade["grenade"], 1600)

    # The two liquid voices overlap as the pod leaves the hand. Crossfade
    # their middle 260 ms at equal power, preserving both the initial rise
    # and the approach to the field opening at 560 ms. Flight lasts 18 ticks.
    lob = list(pcm[130 * MS:240 * MS])
    for i in range(130 * MS):
        angle = math.pi / 2 * i / (130 * MS - 1)
        lob.append(round(pcm[240 * MS + i] * math.cos(angle) +
                         pcm[370 * MS + i] * math.sin(angle)))
    lob.extend(pcm[500 * MS:560 * MS])
    for i in range(4 * MS):
        lob[-1 - i] = round(lob[-1 - i] * i / (4 * MS))
    write(out, "fresh-lob", lob)

    # A manual trigger truncates the sustained field before its natural
    # contraction. Use 25 ms of suction and the final 400 samples of quiet
    # for two ticks of warning, followed by the uncut 480 ms release.
    pull = list(pcm[1048 * MS:1073 * MS])
    for i in range(4 * MS):
        pull[i] = round(pull[i] * i / (4 * MS))
        pull[-1 - i] = round(pull[-1 - i] * i / (4 * MS))
    write(out, "fresh-early", pull + list(pcm[1120 * MS - 400:]))

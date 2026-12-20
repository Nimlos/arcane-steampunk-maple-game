// Tideknife · 12 s. Pivots are in menu pixels, including the (72,76) origin.
function dualIdle(c, draw, t) {
  function settleWrist(t, base, pulse) {
    // Carry both knife and glove about the same wrist. Relax outward until
    // the elbow settles, without the second inward turn on lowering.
    const ease = pulse(7.67,8.36,9.1,10.76)
    return base*(1-ease) - .065*ease
  }

  t = ((t % 12) + 12) % 12
  const u = Math.PI * t / 6
  const sin = Math.sin
  const ramp = v => .5 - .5 * Math.cos(Math.PI * Math.min(1, Math.max(0, v)))
  const pulse = (a,b,d,e) => ramp((t-a)/(b-a)) - ramp((t-d)/(e-d))
  // Return each phase-delayed oscillation to the drawn rest pose on the seam.
  const wave = (rate, delay) => sin(rate*u-delay) + sin(delay)*Math.cos(u)
  const breath = .5 - .5*Math.cos(3*u + .36*sin(3*u) + .27*sin(u))
  const shift = pulse(4.3,6.35,8.35,10.75)
  const lift = pulse(7.84,8.5,8.72,10.06) - .13*pulse(7.35,7.77,7.81,8.2)
  const x = 1.9*shift, y = 1.04*shift - .25*breath
  const rise = -1.52*breath + .25*sin(2*u)
  function turn(px, py, angle, paint) {
    c.save()
    c.translate(px,py)
    c.rotate(angle)
    c.translate(-px,-py)
    paint()
    c.restore()
  }

  // The lining follows the sail with a delay as the hem settles.
  const wind = .026*wave(3,.48) + .011*sin(5*u) - .007*sin(2*u)
  c.save()
  c.translate(x,y + rise*.55)
  turn(175,133,wind, () => {
    draw('Cape lining')
    turn(170,134,.022*wave(3,-.86)+.01*wave(4,.25)-wind*.6, () => draw('Cape sail'))
  })
  c.restore()

  // Knees bend above the boot cuffs. Both sole contacts stay fixed.
  turn(169,207,.052*shift, () => draw('Rear leg'))
  turn(210,209,.042*shift, () => draw('Forward leg'))
  draw('Rear boot')
  draw('Forward boot')
  draw('Boot fastenings')

  c.save()
  c.translate(x,y)
  c.save()
  c.translate(.76*shift,rise)
  draw('Tunic and vest')
  c.restore()
  draw('Belt')
  draw('Satchel')
  draw('Vial')

  c.translate(.76*shift,rise)
  c.save()
  c.translate(.28*shift,.19*breath-.23*sin(3*u))
  turn(187,110,.013*(sin(3*u)-shift), () => {
    turn(180,97,-.027*(2.2*wave(4,.9)+1.25*wave(3,.6)), () => draw('Ponytail'))
    draw('Head')
    draw('Eye')
    // Keep the brow and cheek pixels. Lower the lid over the iris in two steps.
    for (const k of [2.85,7.15,10.95]) {
      const lid = Math.round(2*pulse(k-.093,k-.018,k+.03,k+.145))
      if (lid) {
        c.fillStyle = '#ffcc94'
        c.fillRect(194,98,6,2+lid)
        c.fillStyle = '#430f1e'
        c.fillRect(195,99+lid,5,1)
      }
    }
    draw('Swept fringe')
  })
  c.restore()
  draw('Mantle and collar')

  // The far shoulder lifts first. Knife and glove counter-rotate at the cuff.
  turn(204,137,-.068*lift+.018*sin(3*u), () => {
    draw('Knife arm')
    turn(228,148,settleWrist(t,.066*lift-.038*shift+.014*wave(3,.64),pulse), () => {
      draw('Tideknife')
      draw('Knife fingers')
    })
  })
  // Carry the sword socket through the elbow arc before adjusting the grip.
  turn(169,152,-.102*lift+.018*wave(3,.4), () => {
    draw('Sword arm')
    turn(193,158,.023*lift-.014*wave(3,.8), () => {
      draw('Quayside Blade')
      draw('Sword fingers')
    })
  })
  c.restore()
}

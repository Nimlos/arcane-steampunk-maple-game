// Screen-space joints from guard.json. The painted blade and shield already
// carry their resting angles. Rotate only by the change from that pose.
function guardIdle(c, draw, t) {
  t %= 12
  const u = t * Math.PI / 6, sin = Math.sin
  const ease = z => .5 - .5 * Math.cos(Math.PI * Math.max(0, Math.min(1, z)))
  const pulse = (a,b,d,e) => ease((t-a)/(b-a)) - ease((t-d)/(e-d))
  // Fade the delayed waves into the exact resting key at the loop seam.
  const wind = pulse(0,.65,11.35,12)
  const breath = .5 - .5 * Math.cos(3*u + .36*sin(3*u) + .27*sin(u))
  const shift = pulse(4.3,6.35,8.35,10.75)
  const lift = pulse(7.84,8.5,8.72,10.06) - .13*pulse(7.35,7.77,7.81,8.2)
  const x = 1.65*shift, y = .85*shift - .25*breath
  const rise = -1.52*breath + .25*sin(2*u)
  const turn = (a,b,angle,paint) => {
    c.save()
    c.translate(a,b)
    c.rotate(angle)
    c.translate(-a,-b)
    paint()
    c.restore()
  }

  c.save()
  const draft = wind*(.026*sin(3*u-.48) + .011*sin(5*u) - .007*sin(2*u))
  c.save()
  c.translate(x,y + .6*rise)
  turn(175,133,draft, () => draw('Cape lining'))
  turn(170,134,.4*draft + wind*(.022*sin(3*u+.86) + .01*sin(4*u-.25)),
       () => draw('Cape sail'))
  c.restore()

  // Weight moves over the planted boots. The knees turn inside the cuffs.
  turn(169,207,.052*shift, () => draw('Rear leg'))
  turn(210,209,.042*shift, () => draw('Forward leg'))
  draw('Rear boot')
  draw('Forward boot')
  draw('Boot fastenings')

  c.translate(x,y)
  c.save()
  c.translate(0,rise)
  draw('Tunic and vest')
  c.restore()
  draw('Belt')
  draw('Satchel')
  turn(187,165,.035*sin(2*u)*shift, () => draw('Vial'))

  c.translate(0,rise)
  turn(187,110,.013*(sin(3*u)-shift), () => {
    const wave = wind*(2.2*sin(4*u-.9) + 1.25*sin(3*u-.6))
    turn(180,97,-.027*wave, () => draw('Ponytail'))
    draw('Head')
    draw('Eye')
    const blink = Math.max(...[2.85,7.15,10.95].map(k => pulse(k-.093,k-.018,k+.03,k+.145)))
    const lid = Math.round(2*blink)
    if (lid) {
      // Preserve the painted brow at row 98. Close the lid over the iris.
      c.fillStyle = '#ffcc94'
      c.fillRect(195,99,5,lid+1)
      c.fillStyle = '#430f1e'
      c.fillRect(195,99+lid,5,1)
    }
    draw('Swept fringe')
  })
  draw('Mantle and collar')

  // Keep the hidden handle seated at (231,145) during the brief guard lift.
  turn(204,137,-.09*lift+.018*sin(3*u), () => {
    draw('Shield arm')
    draw('Shield fingers')
    turn(231,145,.053*lift, () => draw('Harbour Shield'))
  })
  turn(169,152,-.102*lift+.018*wind*sin(3*u-.4), () => {
    draw('Sword arm')
    turn(193,158,.023*lift-.014*wind*sin(3*u-.8), () => {
      draw('Quayside Blade')
      draw('Sword fingers')
    })
  })
  c.restore()
}

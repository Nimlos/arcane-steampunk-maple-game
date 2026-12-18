// The 12-second staff study uses menu coordinates and the original 22 layers.
function staffIdle(c, draw, t) {
  const u = (t % 12) * Math.PI / 6
  const sin = Math.sin, cos = Math.cos
  const ramp = v => (1 - cos(Math.PI * Math.min(1, Math.max(0, v)))) / 2
  const event = (a,b,d,e) => ramp((t-a)/(b-a)) - ramp((t-d)/(e-d))
  const breath = (1 - cos(3*u + .36*sin(3*u) + .27*sin(u))) / 2
  const shift = event(4.3,6.35,8.35,10.75)
  const adjust = event(7.84,8.5,8.72,10.06) - .13*event(7.35,7.77,7.81,8.2)
  const hipX = 1.65*shift, hipY = .85*shift - .25*breath
  const x = hipX + .56*shift, y = hipY - 1.52*breath + .25*sin(2*u)
  function turn(cx,cy,angle) {
    c.translate(cx,cy)
    c.rotate(angle)
    c.translate(-cx,-cy)
  }
  // The lining trails the outer sail. Both folds settle at the still on frame zero.
  c.save()
  c.translate(x,y)
  c.save()
  turn(171,127,.024*sin(3*u) - .009*sin(2*u) + .011*sin(5*u))
  draw('Cape lining')
  c.restore()
  turn(166,128,.026*sin(3*u) + .009*sin(4*u) + .005*sin(2*u))
  draw('Cape sail')
  c.restore()

  // Take up the shift between the boot tops and belt. Both soles stay fixed.
  c.save()
  c.translate(0,224)
  c.transform(1,0,-hipX/55,1-hipY/55,0,0)
  c.translate(0,-224)
  draw('Rear leg')
  draw('Forward leg')
  c.restore()
  draw('Rear boot')
  draw('Forward boot')
  draw('Boot fastenings')

  c.save()
  c.translate(x,y)
  draw('Tunic and vest')
  c.restore()
  c.save()
  c.translate(hipX,hipY)
  draw('Belt')
  draw('Satchel')
  draw('Vial')
  c.restore()

  c.save()
  c.translate(x,y)
  c.save()
  c.translate(.28*shift,.19*breath-.23*sin(3*u))
  turn(180,105,.013*sin(3*u)-.013*shift)
  c.save()
  turn(173,92,-.046*sin(4*u)-.032*sin(3*u)+.015*sin(2*u))
  draw('Ponytail')
  c.restore()
  draw('Head')
  draw('Eye')
  const blink = Math.max(...[2.85,7.15,10.95].map(k=>event(k-.093,k-.018,k+.03,k+.145)))
  if (blink > .2) {
    const lid = Math.round(blink*2)
    c.fillStyle = '#f9aa70'
    c.fillRect(188,93,5,1+lid)
    c.fillStyle = '#430f1e'
    c.fillRect(188,94+lid,5,1)
  }
  draw('Swept fringe')
  c.restore()
  draw('Mantle and collar')

  // Solve the lower hand from the upper pivot and the native (32,19) grip vector.
  const angle = .033*adjust + .009*sin(3*u)
  const rise = -1.24*adjust + .45*breath
  const dx = 32*(cos(angle)-1) - 19*sin(angle)
  const dy = rise + 32*sin(angle) + 19*(cos(angle)-1)
  c.save()
  c.translate(197,144)
  c.transform(1,0,dx/33,1+dy/33,0,0)
  c.translate(-197,-144)
  draw('Far arm')
  c.restore()
  c.save()
  c.translate(179,125)
  c.scale(1,1+rise/33)
  c.translate(-179,-125)
  draw('Near arm')
  c.restore()

  // Both gloves share the staff transform. Brighten only the crystal facets.
  c.translate(0,rise)
  turn(179,158,angle)
  draw('Aether Staff')
  draw('Aether crystal')
  c.save()
  c.globalAlpha *= .16*(1-cos(3*u))
  c.fillStyle = '#d6ffff'
  c.beginPath()
  c.moveTo(98,109)
  c.lineTo(112,112)
  c.lineTo(118,121)
  c.lineTo(106,119)
  c.fill()
  c.restore()
  draw('Upper glove')
  draw('Lower glove')
  c.restore()
}

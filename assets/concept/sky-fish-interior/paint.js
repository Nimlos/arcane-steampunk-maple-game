// Draft companion view. A passenger and a freight porter share a morning crossing.
export const meta = { w: 800, h: 450, seed: 113, paper: "#f7deac", scale: 1 }

export default function draw(b, W, H, ctx) {
  const wood = "#ac6850", shade = "#6f4950", ink = "#293f4d", trim = "#e3a46d"
  function band(color, path, radius) {
    const upper = path.map(([x,y]) => [x,y-radius])
    const lower = path.map(([x,y]) => [x,y+radius]).reverse()
    poly(color, [...upper, ...lower])
  }
  function poly(c, pts, opacity = 255) {
    b.noStroke()
    b.noFill()
    b.wash(c, opacity)
    b.polygon(pts)
    b.noWash()
  }
  function rect(c, x, y, w, h) { poly(c, [[x,y],[x+w,y],[x+w,y+h],[x,y+h]]) }
  function oval(c,x,y,rx,ry) {
    poly(c,Array.from({length:36},(_,i)=>[x+rx*Math.cos(i*Math.PI/18),y+ry*Math.sin(i*Math.PI/18)]))
  }
  function line(c,pts,weight=1) {
    b.noFill()
    b.set("rotring",c,weight)
    b.spline(pts,0.55)
    b.noStroke()
  }
  function glaze(name,c,pts,opacity) {
    ctx.part(name)
    b.noStroke()
    b.fill(c,opacity)
    b.fillBleed(0.1,"in")
    b.fillTexture(0.66,0.25,false)
    b.polygon(pts)
    b.noFill()
  }
  ctx.part("through the coach windows")
  rect("#62baea",0,0,W,H)
  glaze("blue altitude","#2687c1",[[0,0],[800,0],[800,108],[668,111],[300,141],[0,167]],95)
  for (const [x,y,w,h] of [[72,277,184,36],[259,275,180,23],[338,254,87,29],[433,259,68,19],[662,289,132,51],[760,254,71,37]]) {
    oval("#e2f1e9",x,y,w,h)
  }
  // A second koi ferry glides past the glass, above a bank of cloud.
  poly("#eadcc6",[[398,149],[414,155],[449,150],[474,132],[470,146],[495,147],[516,152],[534,163],[531,170],
    [514,177],[490,181],[465,178],[440,191],[447,177],[420,167],[395,170],[382,174],[391,162],[374,142]])
  poly("#c9aea0",[[406,160],[443,164],[482,163],[525,160],[532,165],[520,174],[488,179],[455,175]])
  poly("#87c8d3",[[422,160],[451,153],[481,150],[509,154],[521,160],[505,169],[470,172],[439,168]])
  for (const x of [442,456,474,491,507]) poly("#ab8b76",[[x,156],[x+2,154],[x+3,161],[x,169]])
  band("#ae7958",[[417,162],[453,170],[485,172],[524,165]],1.3)
  poly("#c9644d",[[425,154],[446,150],[456,145],[458,151],[453,157],[441,158],[436,161]])
  poly("#c9644d",[[472,147],[484,147],[495,148],[490,153],[486,157],[478,154],[472,156]])
  poly("#c9644d",[[505,151],[515,152],[524,157],[518,159],[513,157],[507,158]])
  poly(ink,[[508,160],[520,158],[526,162],[510,164]])
  band("#ba8a69",[[529,167],[536,170],[540,174]],0.85)

  // Sunlight on the wraparound glass roof continues into the side windows.
  for (const [x,y,w,h] of [[61,2,17,109],[104,0,6,90],[342,10,26,143],[386,5,8,90],[623,0,21,111]]) {
    poly("#a6dde6",[[x,y],[x+w,y],[x+w-56,y+h],[x-53,y+h+4]])
  }
  for (const x of [72,296,587,797]) {
    const arc=[[x-129,-12],[x-71,17],[x-24,53],[x+3,99],[x+10,163],[x+5,241],[x-4,279]]
    const left=arc.map(([px,py])=>[px-5,py])
    const right=arc.map(([px,py])=>[px+5,py]).reverse()
    poly(wood,[...left,...right])
    poly(trim,[...arc,...arc.map(([px,py])=>[px+2,py]).reverse()])
  }
  poly(trim,[[0,300],[205,276],[426,267],[614,268],[800,281],[800,297],[608,284],[420,282],[202,292],[0,319]])
  poly(wood,[[0,316],[216,288],[429,279],[601,279],[800,293],[800,450],[0,450]])
  poly(shade,[[0,402],[218,349],[432,333],[626,333],[800,348],[800,450],[0,450]])
  glaze("scuffed carriage floor","#d88b68",[[30,451],[309,357],[523,338],[602,342],[403,389],[347,451]],122)
  for (const x of [12,125,252,421,623,779]) {
    line("#97665b",[[x,450],[425+(x-425)*0.33,342]],1.6)
  }

  // Clear glass between the collars shows a continuous column of plum-colored mana.
  const mana = "#421c65", amethyst = "#8758a9"
  const main=[[-10,83],[121,62],[200,54],[231,61],[258,62],[289,48],[449,36],[580,34],[718,36],[810,40]]
  band(ink,main,6)
  band("#d6e8ed",main,5)
  band(mana,main,3.8)
  band(amethyst,main.map(([x,y])=>[x,y-2.5]),0.8)
  for (const [x,y] of [[65,70],[154,59],[274,55],[368,42],[520,35],[672,35],[753,38]]) {
    poly(wood,[[x-4,y-7],[x+3,y-7],[x+5,y+6],[x-2,y+8]])
    line(trim,[[x,y-7],[x+2,y+6]],1.4)
  }

  // Parallel service pipes turn down the end bulkhead beside the cargo.
  for (const [dy,metal,highlight] of [[-18,"#965a44","#ebb389"],[17,"#5e7779","#b6d0c6"]]) {
    const run=main.map(([x,y])=>[x,y+dy])
    band(ink,run,4.7)
    band(metal,run,3.6)
    band(highlight,run.map(([x,y])=>[x,y-1.1]),1)
    for (const [x,y] of run.slice(1,-1)) rect(trim,x-2,y-5,4,10)
  }
  // The aft side of the sight glass is clear enough to see the sky through it.
  // Brass unions join the ceiling supply to the lift fitting in the floor.
  const supply = [[613,34],[613,55],[626,68],[626,102]]
  function pipe(path, radius) {
    for (let i=1; i<path.length; i++) {
      const [x,y]=path[i-1], [xx,yy]=path[i]
      const length=Math.hypot(xx-x,yy-y)
      for (const [width,color] of [[radius,ink],[radius-1,"#d6e8ed"],[radius-2.3,mana]]) {
        const dx=(yy-y)*width/length, dy=(x-xx)*width/length
        poly(color,[[x+dx,y+dy],[xx+dx,yy+dy],[xx-dx,yy-dy],[x-dx,y-dy]])
        oval(color,xx,yy,width,width)
      }
    }
  }
  pipe(supply,6)
  pipe([[626,225],[626,251],[643,268],[643,312]],7)
  const glass=[[615,99],[636,99],[644,110],[644,210],[636,224],[616,224],[607,210],[607,111]]
  poly("#d4ebf3",glass,70)
  poly("#56808f",[[615,99],[608,111],[608,210],[616,224],[618,223],[610,209],[610,112],[617,99]])
  poly("#e4f4f4",[[636,99],[644,110],[644,210],[636,224],[634,223],[642,209],[642,111],[634,99]])
  // A curved meniscus leaves a pocket of clear sky above the liquid.
  poly(mana,[[611,125],[616,127],[628,129],[637,126],[640,124],[640,209],[634,220],[618,220],[611,209]])
  poly("#5f3380",[[612,127],[617,129],[618,175],[619,216],[612,208]])
  poly("#32194b",[[636,128],[640,125],[640,209],[634,219],[635,185]])
  oval(amethyst,626,126,14,2.8)
  for(const [x,y,r] of [[630,145,2.8],[623,159,1.4],[634,178,2.1],[623,198,2.6],[628,207,1.1]]) {
    oval("#845aa0",x,y,r,r*1.1)
    oval("#d4badb",x-r*0.27,y-r*0.38,r*0.4,r*0.27)
  }
  poly("#eef7f7",[[611,113],[613,109],[613,142],[611,146]])
  rect("#e7e2ee",638,182,1.2,21)
  for(const y of [98,222]) {
    rect(ink,611,y-5,30,10)
    rect(trim,613,y-3,26,6)
    for(const x of [617,633]) rect(wood,x,y-3,3,6)
  }
  // The terminal carries the same three curved metal bands seen under the hull.
  oval(ink,643,316,33,12)
  oval("#65516f",643,313,30,9)
  oval("#b897d3",643,311,23,5)
  oval(wood,643,310,13,4)
  oval(ink,646,250,10,10)
  oval("#f7d69e",646,250,7.5,7.5)
  poly(wood,[[645,252],[646,248],[651,245]])
  // Cushioned bench, a traveller watching the shoal, and a smaller companion.
  poly(ink,[[310,301],[454,286],[486,292],[486,303],[325,323],[310,318]])
  poly("#528786",[[310,300],[310,287],[446,274],[456,284],[466,291],[327,308]])
  for (const x of [323,451]) rect(ink,x,306,6,29)
  oval("#473e47",376,226,12,14)
  oval("#ae735c",383,230,8,11)
  poly("#315662",[[368,240],[385,240],[390,246],[397,266],[407,271],[405,276],[389,272],[383,262],
    [387,281],[369,290],[351,288],[358,272],[361,250]])
  poly(trim,[[366,242],[384,237],[389,244],[378,249],[359,254]])
  poly(ink,[[356,286],[385,281],[407,285],[411,313],[418,319],[405,322],[398,299],[370,300]])
  poly(shade,[[383,283],[416,280],[426,304],[436,307],[426,313],[416,309],[409,293],[387,296]])
  oval(ink,430,248,8,9)
  poly("#c17b50",[[424,255],[435,254],[445,267],[457,257],[460,260],[446,275],[438,272],[441,285],[421,287]])
  poly(ink,[[422,285],[431,284],[441,290],[445,306],[451,308],[450,312],[440,311],[435,295],[424,294]])
  poly(shade,[[432,285],[441,283],[451,284],[455,300],[461,302],[460,306],[451,305],[446,290],[436,293]])

  // Freight in the same compartment, seen close on the left.
  function crate(x,y,w,h) {
    const d=w*0.27
    poly("#a36748",[[x,y],[x+w,y+9],[x+w,y+h+9],[x,y+h]])
    poly("#825247",[[x+w,y+9],[x+w+d,y-2],[x+w+d,y+h-2],[x+w,y+h+9]])
    poly("#e0a471",[[x,y],[x+d,y-11],[x+w+d,y-2],[x+w,y+9]])
    for (const a of [0.16,0.82]) {
      poly("#3e5458",[[x+w*a,y+a*9],[x+w*a+5,y+a*9+1],[x+w*a+5,y+h+a*9],[x+w*a,y+h+a*9]])
      line("#516569",[[x+w*a,y+a*9],[x+w*a+d,y-11+a*9]],2.5)
    }
    line(trim,[[x+w*0.23,y+h-6],[x+w*0.76,y+11]],3)
  }
  crate(-26,342,114,68)
  crate(51,363,97,63)
  crate(53,320,81,38)
  // A porter with one hand on the freight trolley.
  oval(ink,189,259,11,12)
  oval("#b88065",184,264,8,10)
  poly(ink,[[172,258],[179,248],[193,245],[202,253],[203,258],[186,257],[169,262]])
  poly("#3c7071",[[181,274],[198,273],[205,280],[211,314],[207,330],[177,332],[175,306],[164,315],
    [148,316],[147,310],[159,308]])
  poly("#d19d6d",[[178,280],[184,278],[189,299],[200,300],[202,328],[177,330],[177,315],[181,303]])
  poly(ink,[[178,330],[205,328],[207,347],[201,374],[210,379],[196,383],[192,374],[194,347],
    [188,349],[181,376],[169,378],[172,371]])
  line(ink,[[128,316],[139,309],[152,311]],3)
  // Near doorway, cropped, to frame the traveller's view.
  poly(ink,[[718,450],[744,346],[757,246],[759,149],[748,77],[718,0],[800,0],[800,450]])
  line(trim,[[719,0],[746,76],[756,155],[754,251],[743,343],[718,450]],4)
}

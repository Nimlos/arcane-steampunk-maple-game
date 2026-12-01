// Draft world study. A sky ferry built in the shape of a koi, seen from its boarding quay.
export const meta = { w: 900, h: 506, seed: 426, paper: "#70c5ee", scale: 1 }

export default function draw(b, W, H, ctx) {
  function band(color, path, radius) {
    const upper = path.map(([x,y]) => [x,y-radius])
    const lower = path.map(([x,y]) => [x,y+radius]).reverse()
    polygon(color, [...upper, ...lower])
  }
  function polygon(color, points, opacity = 255) {
    b.noStroke()
    b.noFill()
    b.wash(color, opacity)
    b.polygon(points)
    b.noWash()
  }
  // Sample a chain of cubic arcs for fins, rolling clouds and the fish's back.
  function curve(start, segments) {
    const points = [start]
    for (const [ax, ay, bx, by, x, y] of segments) {
      const [sx, sy] = points[points.length - 1]
      for (let i = 1; i <= 8; i++) {
        const t = i / 8, u = 1 - t
        points.push([u**3*sx + 3*u*u*t*ax + 3*u*t*t*bx + t**3*x,
                     u**3*sy + 3*u*u*t*ay + 3*u*t*t*by + t**3*y])
      }
    }
    return points
  }
  function shape(color, start, segments) { polygon(color, curve(start, segments)) }
  function ink(color, pts, weight = 1) {
    b.noFill()
    b.set("rotring", color, weight)
    b.spline(pts, 0.6)
    b.noStroke()
  }
  function oval(color, x, y, rx, ry) {
    polygon(color, Array.from({length: 32}, (_, i) => {
      const a = i * Math.PI / 16
      return [x + rx * Math.cos(a), y + ry * Math.sin(a)]
    }))
  }
  function wash(name, color, pts, opacity) {
    ctx.part(name)
    b.noStroke()
    b.fill(color, opacity)
    b.fillBleed(0.12, "in")
    b.fillTexture(0.55, 0.20, false)
    b.polygon(pts)
    b.noFill()
  }
  ctx.part("open sky")
  wash("high cobalt", "#247bbc", [[-15,-15],[915,-15],[915,50],[700,62],[470,41],[245,79],[-15,104]], 94)
  const cloud = curve([-45,390], [[0,363,30,384,52,353],[69,311,102,316,124,341],
    [161,319,178,344,187,350],[215,344,246,352,266,368],[297,362,320,373,347,387],
    [408,382,447,401,491,400],[533,375,573,383,606,367],[631,332,670,332,696,349],
    [713,304,752,302,775,326],[801,307,831,320,841,338],[869,331,893,340,930,325]])
  polygon("#e3f2ed", [...cloud,[930,520],[-45,520]])
  wash("cloud shadows", "#93bed4", [[-5,396],[85,373],[141,377],[243,399],[170,399],[99,392],[-5,419]], 116)
  wash("eastern cloud shadows", "#97b4ce", [[539,406],[666,376],[730,369],[824,347],[914,353],[914,374],[799,367],[682,397]], 116)

  // A small shoal high in the distance establishes the direction of travel.
  for (const [x,y,s] of [[627,78,1],[722,59,0.53],[765,71,0.38]]) {
    const pts = [[-40,-2],[-51,-12],[-48,1],[-55,8],[-38,4],[-15,9],[3,12],[18,8],[30,3],[26,-1],[8,-7],[-10,-7],[-23,-11],[-20,-5]]
    polygon("#568daa", pts.map(([dx,dy]) => [x+s*dx,y+s*dy]))
  }

  ctx.part("carrier")
  const dark = "#203d4e", mana = "#421c65"
  const copper = "#995a43", brass = "#edbe79", cream = "#fff2d6"
  const enamel = "#f4e4cb", red = "#d74e35", shadow = "#c8ada2"
  // A split rudder of ivory sailcloth, tensioned between brass spars.
  shape(copper,[268,208],[[216,202,165,148,106,131],[121,157,150,189,173,207],
    [149,228,125,244,107,256],[164,257,220,241,266,228]])
  shape(enamel,[250,213],[[205,203,160,154,119,141],[140,171,166,192,185,208],
    [165,230,141,241,123,249],[176,246,217,236,251,225]])
  for (const rib of [[[123,145],[187,198],[246,217]],[[128,248],[184,226],[246,220]]]) {
    band(brass,rib,1.8)
  }
  // The aft dorsal sail folds down against the ridge of the hull.
  shape(copper,[299,187],[[377,158,441,133,481,92],[496,106,498,127,506,144],
    [472,161,370,187,299,187]])
  shape(enamel,[321,180],[[390,155,442,134,479,100],[482,110,487,128,491,143],
    [445,156,380,177,321,180]])
  for (const x of [393,431,467]) {
    const y= x===393 ? 155 : x===431 ? 139 : 113
    polygon(brass,[[x,y],[x+2,y-2],[x+14,153],[x+11,156]])
  }
  shape(shadow,[621,248],[[657,255,678,264,687,269],[652,270,612,266,586,261]])
  const body = curve([239,210],[[320,204,348,159,442,140],[541,119,622,129,682,145],
    [731,156,758,174,778,198],[792,202,792,212,779,216],[773,236,742,249,709,254],
    [642,280,561,295,475,278],[404,267,356,244,301,232],[270,225,249,227,235,229]])
  polygon(enamel,body)
  shape(shadow,[257,220],[[359,226,425,247,515,251],[601,256,685,246,771,222],
    [744,249,670,272,602,280],[531,292,454,274,395,253],[345,234,300,224,257,220]])
  // Three irregular red fields on the crown, with bare enamel between them.
  shape(red,[302,198],[[339,184,359,165,409,150],[432,145,439,143,450,141],
    [451,154,434,161,437,170],[439,181,429,190,410,188],[384,181,375,206,351,207],
    [330,208,334,195,302,198]])
  shape(red,[481,137],[[517,128,546,128,573,130],[587,140,572,147,573,153],
    [576,165,559,175,538,168],[522,168,521,182,506,179],[487,172,510,154,493,152],
    [485,149,479,145,481,137]])
  shape(red,[627,138],[[659,140,700,151,729,167],[729,173,717,180,704,177],
    [689,174,687,186,672,183],[650,178,658,163,639,160],[628,156,622,148,627,138]])
  wash("vermilion glaze","#a93836",curve([345,184],[[364,171,386,162,405,158],
    [402,169,386,173,385,181],[373,193,356,197,345,184]]),85)

  // Curved expansion joints cross the paintwork. Paired rivets catch the light.
  for (const [x,y,base] of [[333,183,238],[458,138,272],[587,131,280],[670,146,265]]) {
    const joint=[[x,y],[x+4,y+12],[x+6,(y+base)/2],[x+1,base-8],[x-3,base]]
    band("#a38a7d",joint,0.9)
    for (let ry=y+9; ry<base-4; ry+=14) {
      oval(copper,x+1,ry,1.55,1.45)
      oval(cream,x+0.6,ry-0.5,0.65,0.55)
    }
  }
  // A service hatch on the crown and a short guardrail at human scale.
  band(copper,[[510,130],[532,128],[561,128]],2.5)
  for (const x of [516,530,544,557]) polygon(copper,[[x,127],[x,117],[x+1.6,117],[x+2,127]])
  band(brass,[[516,117],[532,116],[557,117]],1.2)
  // The vaulted glass envelope shares its ribs with the cabin and freight deck.
  const crown = curve([280,211],[[371,186,405,144,522,141],[617,136,685,154,741,181]])
  const keel = curve([741,215],[[683,248,610,264,535,262],[440,259,346,230,280,219]])
  polygon(dark,[...crown,...keel])
  shape("#78b9c9",[288,212],[[379,187,410,149,523,145],[612,141,680,156,736,183],
    [741,191,741,206,736,213],[669,246,605,259,535,258],[448,256,355,231,288,218]])
  // Reflections of sky above and the shadowed far wall below the deck.
  shape("#aedee1",[323,205],[[394,173,444,148,530,146],[604,143,676,156,719,178],
    [648,155,590,154,548,159],[465,163,397,190,323,205]])
  shape("#538c9c",[317,217],[[426,196,568,183,698,197],[667,201,639,211,619,217],
    [531,205,436,211,317,217]])
  for (const [x,y,w] of [[399,175,8],[421,168,4],[488,151,14],[517,149,5],[609,151,10],[626,154,4]]) {
    polygon("#d5f1eb",[[x,y],[x+w,y-2],[x+w-21,y+37],[x-19,y+34]],180)
  }
  const deck=[[307,217],[384,215],[471,207],[556,206],[635,210],[704,218]]
  band(copper,deck,2.1)
  for (const [x,y] of [[401,212],[412,211],[499,205],[509,205],[573,206],[615,208]]) {
    oval("#e5bda0",x,y-9,2.6,2.9)
    polygon(dark,[[x-2,y-6],[x+2,y-6],[x+4,y],[x-4,y]])
  }
  for (const [x,y] of [[354,214],[364,214],[378,213]]) {
    polygon(copper,[[x,y-6],[x+8,y-7],[x+8,y],[x,y+1]])
  }
  for (const [x,top,bottom] of [[346,191,232],[398,166,245],[458,150,255],[530,143,261],[604,145,257],[671,157,243],[713,172,228]]) {
    const rib=curve([x,top],[[x+13,top+18,x+10,bottom-18,x-2,bottom]])
    band(copper,rib,2.2)
    band(brass,rib.map(([px,py])=>[px+1.4,py]),1.2)
  }
  // Three pipes share the keel, then separate to supply the bridge and rudder.
  const pipes=[
    {path:[[250,218],[292,220],[367,233],[436,242],[541,246],[609,244],[644,224],[683,218],[718,212]],metal:"#bc7656",light:"#ffcca0"},
    {path:[[263,224],[295,227],[365,241],[433,250],[536,254],[608,252],[652,233],[720,222],[755,211]],metal:mana,light:"#d0bfdb"},
    {path:[[380,250],[449,260],[539,265],[615,260],[666,240],[723,229]],metal:"#9d794e",light:brass}
  ]
  for (const {path,metal,light} of pipes) {
    band(dark,path,3.8)
    band(metal,path,3)
    band(light,path.map(([x,y])=>[x,y-1.1]),0.95)
    for (const [x,y] of path.slice(1,-1)) {
      polygon(dark,[[x-3,y-4],[x+1,y-4],[x+3,y+4],[x-1,y+4]])
      polygon(brass,[[x-1,y-4],[x+1,y-4],[x+2,y+4],[x,y+4]])
    }
  }
  // Through the cabin wall, a sight glass on the forward rib feeds the lift shoe.
  polygon(copper,[[633,156],[637,157],[637,170],[633,171]])
  polygon(dark,[[630,169],[640,169],[642,173],[642,199],[639,204],[631,204],[628,199],[628,174]])
  polygon("#8fcbd5",[[632,172],[638,172],[640,175],[640,198],[638,201],[632,201],[630,198],[630,175]])
  polygon(mana,[[630,178],[635,179],[640,177],[640,198],[638,201],[632,201],[630,198]])
  oval("#9a75b5",635,178,5,1.1)
  oval("#cbb2d8",636,186,0.9,1.1)
  polygon("#e4e9f1",[[630,174],[631,173],[631,190],[630,192]])
  for(const y of [170,202]) band(brass,[[629,y],[641,y]],1.6)
  const feed=curve([635,204],[[635,216,641,215,641,228],[641,236,632,238,632,246],
    [632,253,618,259,618,270]])
  polygon("#d6dbe4",[...feed,...feed.map(([x,y])=>[x+5,y]).reverse()])
  polygon(mana,[...feed.map(([x,y])=>[x+1,y]),...feed.map(([x,y])=>[x+4,y]).reverse()])
  // A shallow lens sits in the keel. Thin crescents follow its underside.
  shape(dark,[591,272],[[606,267,636,264,653,263],[645,278,612,290,591,272]])
  shape("#a487bc",[594,273],[[610,275,636,268,649,265],[638,280,610,284,594,273]])
  band(brass,[[590,272],[605,272],[631,267],[651,262]],2)
  for (const [offset,color] of [[6,"#d4c3e1"],[12,"#decfe8"]]) {
    const arc=curve([594,275+offset],[[612,286+offset,640,277+offset,652,264+offset]])
    band(color,arc,0.9)
  }
  // The pilothouse glazing wraps around the bow in place of the koi's eye.
  const bridge=[[681,185],[710,177],[739,180],[758,192],[750,202],[713,201],[684,207]]
  polygon(copper,bridge)
  polygon("#25485a",[[685,186],[711,180],[737,183],[753,192],[748,199],[711,198],[687,203]])
  polygon("#8bced8",[[690,187],[707,183],[700,198],[689,201]])
  polygon("#679fae",[[712,182],[734,185],[726,195],[707,196]])
  band(brass,[[711,180],[708,197]],1.7)
  band(brass,[[737,183],[731,198]],1.6)
  // Two swept brass feelers on the nose echo a koi's barbels.
  for (const feeler of [
    [[777,213],[794,217],[801,225],[808,230],[816,231]],
    [[769,219],[777,230],[782,238],[790,243],[799,244]]
  ]) {
    band(copper,feeler,1.8)
    band(brass,feeler,0.85)
  }
  polygon(copper,[[752,212],[777,203],[787,205],[786,211],[775,216],[754,218]])
  band(brass,[[756,213],[777,207],[785,207]],1.3)
  for (let i=0;i<3;i++) {
    polygon(dark,[[654+i*6,186],[657+i*6,185],[653+i*6,200],[649+i*6,204]])
  }

  // At cruising trim the plane stays nearly edge-on.
  shape(copper,[565,244],[[526,253,459,264,394,266],[422,255,503,244,553,239]])
  shape(enamel,[550,245],[[491,257,452,260,412,263],[453,252,512,246,550,245]])
  polygon(red,[[432,259],[465,252],[486,250],[477,254],[455,259]])
  for (const [x,y,r] of [[558,244,10],[250,219,8]]) {
    oval(copper,x,y,r,r)
    oval(brass,x,y,r-2,r-2)
    oval(dark,x,y,r*0.42,r*0.42)
    band("#afced2",[[x-2,y+2],[x+2,y-2]],0.85)
  }
  // A loading door below the passenger deck.
  polygon(copper,[[354,240],[391,244],[389,252],[354,245]])
  for (const x of [361,373,385]) oval(brass,x,244+(x-361)*0.13,1.5,1.5)

  // The edge of a boarding quay. Two waiting travellers give the fish scale.
  polygon("#65929a",[[579,506],[666,468],[725,463],[783,416],[855,422],[900,397],[900,506]])
  polygon("#294959",[[-10,418],[103,404],[225,409],[216,423],[155,430],[113,456],[78,506],[-10,506]])
  polygon("#bd8156",[[-10,416],[104,400],[231,407],[222,414],[107,410],[-10,427]])
  for (const [x,y] of [[39,409],[95,401],[147,403],[208,406]]) {
    polygon(dark,[[x-1,y],[x-1,y-14],[x+2,y-15],[x+2,y]])
  }
  ink("#715c53",[[40,397],[64,400],[95,389],[122,396],[147,391],[175,398],[208,394]],0.8)
  for (const [x,y,s] of [[170,403,1],[184,404,0.76]]) {
    oval(dark,x,y-16*s,2.5*s,3*s)
    polygon(dark,[[x-2*s,y-13*s],[x+2*s,y-13*s],[x+4*s,y-4*s],[x+2*s,y],[x,y-4*s],[x-2*s,y],[x-3*s,y-4*s]])
  }
}

-- Veyra's two-storey tea house, 256 × 232 in side elevation.
-- The sky-blue kettle vents above two quiet serving bays. The moving
-- cups, rider, walks and the vendor's counter belong in front.
-- Visual target: veyra-v3
local palette = {table.unpack((require("palette")))}
local function ramp(name,list)
  local tones = {}
  for i,t in ipairs(list) do
    tones[i] = name..i
    palette[#palette+1] = {tones[i],"#"..t}
  end
  return tones
end
-- Borrow the stone, gilding and enamel from Veyra's gatehouses.
local stone = ramp("marble",{
  "241e39","323058","424676","5a6093","777db0","989dc4",
  "b9bbda","d8cdd9","ead6cf","ffe5ce","fff3d4","fffef1"
})
local gold = ramp("gilt",{
  "402039","743639","a85229","d97a24","fba825","ffda58","fff399","ffffdf"
})
local blue = ramp("blue",{
  "1c2753","193769","164b82","0d64a2","0d8cbe","20b6d5","66e1ec","bef9fe","fffef4"
})
local jade = ramp("silk",{
  "192844","0c444f","07595b","06786b","079887","13b49d","3cd7b5","8ff6c5","eaffdb"
})
local tea = ramp("lacquer",{
  "241b34","382139","532942","763140","964436","b95f37","d88849","efa755","ffd881"
})
local honey = ramp("stained",{
  "52243a","8c3237","bd452a","ea601f","fb8923","ffac24","ffcd37","ffe178","fff5ac","fffcea"
})
local dusk = ramp("well",{
  "1c1834","262040","2e2a4d","393459","423f68","504f78","5c6189","73749b"
})
local haze = ramp("porch",{
  "1e2245","272e53","2d3e64","38507b","41648e","5280a1","709cb3","88b6c4","aad6d9"
})
local green = ramp("leaf",{
  "182943","144a55","147152","459a38","95cd28","d4ee27","f7f554","fffdaa"
})
local rose = ramp("petal",{
  "422458","703788","ac50b3","e66dcb","ffb0dd","ffe3f1","fffcf2"
})
local vapor = ramp("steam",{"76ace1a9","aee8fcdd","e2f7ffed","fffff1"})
local warm = ramp("glow",{"ff822421","ff961035","ffaf3737","ffe87f32"})
local shade = ramp("veil",{"1c1c371b","15162b39","17153265","15162b90"})
local curves = require("arcane.curves")
local metal = require("arcane.materials")
local brass = {gold[1],gold[2],gold[3],gold[4],gold[6],gold[7]}
local s = px.sprite{w=256,h=232,palette=palette}
local c = s:layer("structures")
local ink = stone[1]
local floor,abs,min,max,sqrt = math.floor,math.abs,math.min,math.max,math.sqrt
local function round(x) return floor(x+.5) end
local function bands(x,y,w,ramp,tones)
  for i,t in ipairs(tones) do c:fill(x,y+i-1,w,1,ramp[t]) end
end
local function flutes(x,y,h,ramp,tones)
  for i,t in ipairs(tones) do c:fill(x+i-1,y,1,h,ramp[t]) end
end
local function trim(x,y,w)
  bands(x,y,w,gold,{1,6,4,2,1})
  c:fill(x+1,y+1,w//4,1,gold[8])
  c:fill(x+1,y+2,w//4,1,gold[6])
  c:fill(x+w-w//4-1,y+1,w//4,1,gold[5])
  for _,u in ipairs({x,x+w-1}) do c:fill(u,y,1,5,ink) end
  for u=x+3,x+w-4,12 do metal.rivet(c,u,y+1,brass,u<x+w*.6) end
end
local function cornice(x,y,w)
  bands(x,y,w,stone,{1,11,9,8,7,5,3,1})
  for u=x,x+w-9,15 do
    flutes(u,y+1,5,stone,{5,9})
    c:fill(u+1,y+1,8,1,stone[12])
    c:fill(u+2,y+2,5,1,stone[10])
    c:fill(u+7,y+4,3,1,stone[8])
    c:fill(u+9,y+3,4,1,stone[7])
  end
  c:fill(x+w-4,y+1,4,5,stone[5])
  flutes(x+w-2,y+1,5,stone,{4,1})
  c:fill(x,y,1,7,ink)
end
local function mason(x,y,w,h,light)
  c:fill(x,y,w,h,stone[3])
  for j=0,h//8 do
    for i=0,w//16+1 do
      local u=x+16*i-(j%2)*8
      local a,b,v=max(x+1,u),min(x+w-2,u+14),y+j*8
      local k=light+(i+j*3)%2
      local r=min(7,h-j*8)
      if b>=a and r>0 then
        c:fill(a,v,b-a+1,r,stone[k])
        c:fill(a,v,b-a+1,1,stone[k+1])
        c:fill(a,v,1,r,stone[k+1])
        c:fill(b,v,1,r,stone[k-1])
        if b-a>9 and r>5 then
          c:fill(a+2,v+1,4,1,stone[k+1])
          c:fill(b-4,v+5,4,1,stone[k-1])
          c:line(a+3,v+4,a+5,v+3,stone[k+1])
        end
      end
    end
  end
end
local function pier(x,y,h)
  local t={1,7,10,9,8,10,11,10,9,8,7,5,4,1}
  for j=0,h-1 do
    local shadow=j<8 and 3 or j<13 and 1 or 0
    for i,a in ipairs(t) do
      local shade=a-shadow
      if j%13==3 then shade=shade-2
      elseif j%13==4 then shade=shade+1
      elseif i>2 and i<11 then
        shade=shade+round(.65*math.sin(j*.7+i*.8+x))
      end
      c:px(x+i-8,y+j,stone[min(12,max(1,shade))])
    end
  end
  for _,u in ipairs({x-7,x+5}) do
    flutes(u,y,h,gold,{1,u<x and 6 or 4,1})
  end
  cornice(x-10,y,21)
  trim(x-9,y+6,19)
  trim(x-9,y+h-14,19)
  cornice(x-10,y+h-8,21)
end

-- A quiet bank of blue daylight behind the rider. The service recess
-- continues behind the left guide, so the white saucer reads in motion.
local function entry(base,height)
  local top=base-height
  c:fill(62,top,116,height,dusk[2])
  local cx=130
  local shoulder=base-34
  for x=93,166 do
    for y=top,base-1 do
      local d=sqrt((x-cx)^2+(.93*max(0,shoulder-y))^2)
      local t
      if d<27 then
        local k=4+(y>base-36 and 1 or 0)+(y>base-16 and 1 or 0)
        if x>149 then k=k-1 end
        t=haze[k]
      elseif d<29 then t=haze[2]
      elseif d<30 then t=haze[4]
      elseif d<32 then t=dusk[1]
      elseif d<34 then t=tea[d<33 and 5 or 3]
      else t=dusk[d<36 and 2 or 3] end
      c:px(x,y,t)
    end
  end
  -- Soft silhouettes of the distant terraces seen through a rear window.
  for _,p in ipairs({{104,15,7},{111,12,4},{115,8,6},{140,10,8},{148,21,6}}) do
    local x,h,w=table.unpack(p)
    c:fill(x,base-h,w,h,haze[4])
    c:fill(x,base-h,w,1,haze[6])
    c:fill(x+1,base-h-2,w-2,2,haze[4])
    c:line(x+w//2,base-h-5,x+w//2,base-h-2,haze[4])
    if w>=6 then
      c:fill(x+1,base-h+2,2,3,haze[3])
      c:fill(x+w-2,base-h+2,1,3,haze[3])
    end
  end
  for _,p in ipairs({{107,29,5},{115,28,12},{122,27,6},{141,39,10},{144,40,4},{143,16,7},{110,15,10}}) do
    c:fill(p[1],base-p[2],p[3],1,haze[p[2]>35 and 5 or 6])
  end
  bands(96,base-5,68,haze,{2,5,4,3,2})
  c:fill(107,base-4,22,1,haze[6])
  c:fill(142,base-2,14,1,haze[5])
end
local function guide(x)
  for y=42,231 do
    local lit=(y>119 and y<166) or (y>91 and y<104)
    local shadow=x<100 and ((y>52 and y<91) or (y>184 and y<216))
    local k=shadow and -2 or lit and 1 or 0
    flutes(x-3,y,1,gold,{1,4+k,1,6+k,4+k,2,1})
    c:px(x-1,y,haze[shadow and 2 or 4])
    c:px(x-2,y,haze[shadow and 3 or 6])
    if shadow then
      c:px(x,y,tea[4])
      c:px(x+1,y,tea[3])
    end
  end
  for _,y in ipairs({46,118,167,220}) do
    trim(x-5,y,11)
    flutes(x-4,y+5,3,gold,{1,6,4,2,3,5,3,2,1})
    metal.rivet(c,x-1,y+5,brass,true)
    c:fill(x-4,y+8,9,1,ink)
  end
end

-- The roof is a kettle in profile. The brass flue falls into the left
-- shoulder and the sky shows through a loop of rolled copper on the right.
local function spout()
  -- A little cloud of steam peels off the lip in the west wind.
  c:grid(25,1,{
    "...........bb..aaa...............",
    ".....bb..bwwwwbbbb...bb..........",
    "...bbwwwwwwwwwwwwwwbbwwbb.....bb.",
    "..bwwwwbbccwwwwwwwwwwwwwwbbb.bbb.",
    ".bwwwbb.cccccccccccwwwwwwwwwwwbb.",
    ".bwwbc..abbbbbbbbbbbbbbbbwwwbb...",
    "..bbca...aaaccccbba......bbba....",
    "...bcccca..aabbbbba..............",
    "....aabbbcc..acccba..............",
    "........aabbcccbba...............",
    "..........cbwwcba................",
    "..........bwwcba.................",
    "...........bbba..................",
  },{a=vapor[1],b=vapor[2],c=vapor[3],w=vapor[4]})
  -- Inset facets on the swan-necked flue.
  local function flute(a,b,d,e,f,g,h,i,tone)
    local upper = curves.cubic(a,b,d,e)
    local lower = curves.cubic(f,g,h,i)
    for j=2,#upper do
      c:poly({upper[j-1],upper[j],lower[j],lower[j-1]},tone)
    end
  end
  flute({29,15},{53,12},{47,32},{84,23},{34,18},{44,26},{39,47},{78,44},ink)
  flute({31,16},{53,13},{48,33},{83,24},{35,18},{45,26},{40,46},{77,43},gold[3])
  flute({33,16},{52,13},{47,32},{82,24},{36,17},{47,24},{43,42},{79,39},gold[5])
  flute({35,16},{52,13},{47,32},{82,24},{37,16},{52,15},{48,35},{80,30},gold[7])
  flute({42,20},{51,28},{51,37},{79,34},{44,22},{50,32},{51,39},{78,36},gold[4])
  c:path(curves.cubic({41,20},{50,28},{44,44},{79,40}),gold[2])
  c:path(curves.cubic({43,16},{48,17},{50,22},{58,24}),gold[8])
  trim(27,14,21)
  c:fill(29,15,9,1,gold[8])
  for i,t in ipairs({1,7,5,3,1}) do c:line(53+i,23,46+i,34,gold[t]) end
  metal.rivet(c,53,26,brass,true)
  metal.rivet(c,50,31,brass,true)
end
local function handle()
  local loop=curves.contour({
    {{173,31},{198,9},{227,5},{227,22}},
    {{227,22},{227,34},{208,43},{187,37}},
  })
  local function tube(radius,dx,dy,tone)
    for _,p in ipairs(loop) do c:circle(p[1]+dx,p[2]+dy,radius,tone,true) end
  end
  tube(5,0,0,ink)
  tube(4,0,0,gold[2])
  tube(3,0,-1,gold[4])
  tube(2,-1,-1,gold[6])
  tube(1,-1,-2,gold[7])
  c:path(curves.cubic({192,16},{200,11},{212,9},{218,10}),gold[8])
  c:path(curves.cubic({197,20},{205,16},{215,14},{219,17}),gold[3])
  for i,t in ipairs({1,7,5,4,2,1}) do c:line(202+i,8,205+i,19,gold[t]) end
  metal.rivet(c,206,11,brass,true)
end
local function dome()
  -- The blue gores meet under a scalloped lid. Broad, broken reflections
  -- of the falls run down the left panels and die away to the right.
  local cx=128
  for y=10,42 do
    local w=67*sqrt(1-((42-y)/32.5)^2)
    for x=round(cx-w),round(cx+w) do
      local u=(x-cx)/w
      local rib=round(u*4)
      if abs(u)>.84 then rib=u<0 and -3.58 or 3.58 end
      local offset=(u-rib*.25)*w
      local row=(y-8)/5
      local tile=u*8+floor(row)%2*.5
      local v=row%1+1.5*(tile-round(tile))^2
      local light=6.5-2*(u+.48)^2-(y-20)*.074
      if v>1 or v<.2 then light=light-.88 end
      if y>=36 or y<15 then light=light-1 end
      local flash=((x-97)*.15+(y-22)*.16)^2+((y-22)*.21)^2
      if flash<.6 then light=light+2.6
      elseif flash<3 and v<.9 then light=light+1.4
      elseif offset<-2 and offset>-6 and y<30 then light=light+.8 end
      local tone=blue[min(9,max(1,round(light)))]
      if abs(x-cx)>=w-1.2 then tone=ink
      elseif abs(x-cx)>=w-2.2 then tone=gold[u<0 and 7 or 4]
      elseif abs(x-cx)>=w-3.2 then tone=gold[3]
      elseif offset>=-2.5 and offset<2.5 then
        local k=floor(offset+3.5)
        local g={1,u<.12 and (y<28 and 8 or 7) or 6,u<0 and 5 or 4,3,1}
        tone=gold[g[k]]
      elseif offset>=2.5 and offset<4 then tone=blue[max(1,round(light)-2)] end
      c:px(x,y,tone)
    end
  end
  for x=62,194 do
    local y=round(42-32.5*sqrt(1-((x-cx)/67)^2))
    c:px(x,y-1,ink)
    c:px(x,y,gold[x<119 and 8 or x<158 and 6 or 5])
    c:px(x,y+1,gold[x<112 and 5 or 3])
  end
  -- A lifted lid with a small porcelain knob.
  c:ellipse(128,12,24,5,ink,true)
  c:ellipse(128,12,22,4,gold[5],true)
  c:ellipse(124,11,13,3,gold[7],true)
  c:ellipse(122,10,7,1,gold[8],true)
  trim(102,12,53)
  c:grid(121,1,{
    "....iiiii....",
    "...iWyyggi...",
    "..iWWssygai..",
    "..iWsbbbyai..",
    "..iybdddggi..",
    "...igaaaui...",
    "....igaui....",
    "...iWyggai...",
    ".iiWWyygaaii.",
    "iWyyygggaaaui",
    "ibbbbbbbbbbbi",
  },{i=ink,b=blue[5],s=blue[7],d=blue[2],W=gold[8],y=gold[7],g=gold[5],a=gold[4],u=gold[2]})
end

-- Sunlit silk. Each sewn panel opens out towards its own fluted hem.
local function canopy(x,y,n,width,height,cloth)
  local w=n*width
  local spread=12
  for j=0,height-1 do
    local pad=round(spread*(1-j/height)^2)
    local left=x+pad
    local span=w-2*pad
    for i=0,span-1 do
      local u=(i+.5)*n/span
      local fold=(u%1)*width
      local k=round(6.6-1.9*j/height+1.4*math.cos((fold/width-.26)*math.pi*2))
      if j==0 or i==0 or i==span-1 then c:px(i+left,y+j,ink)
      elseif fold<.7 then c:px(i+left,y+j,gold[7])
      elseif fold<1.6 then c:px(i+left,y+j,gold[4])
      elseif fold>width-1.4 then c:px(i+left,y+j,cloth[3])
      else
        if j==1 then k=8 end
        if j==height-1 then k=4 end
        c:px(i+left,y+j,cloth[k])
      end
    end
  end
  local hem=y+height
  c:fill(x,hem,w,1,gold[7])
  c:fill(x,hem+1,w,1,cloth[3])
  for i=0,n-1 do
    local left=x+i*width
    for j=0,width-1 do
      local u=(j+.5)/width
      local depth=round(1+5*sqrt(1-(2*u-1)^2))
      local k=round(4.5+math.cos((u-.3)*math.pi*2))
      c:fill(left+j,hem+2,1,depth,cloth[k])
      c:fill(left+j,hem+depth,1,2,gold[4])
      c:px(left+j,hem+depth,gold[j<width*.44 and 7 or 6])
      c:px(left+j,hem+depth+2,gold[1])
    end
    c:fill(left,hem,1,5,ink)
    c:fill(left+1,hem,1,5,gold[6])
    c:fill(left+2,hem,4,1,gold[8])
    c:fill(left+4,hem+2,3,1,cloth[6])
    c:fill(left,hem+5,3,3,gold[1])
    c:fill(left+1,hem+6,1,1,gold[7])
    c:px(left+1,hem+8,gold[4])
  end
  c:fill(x+w-1,hem,1,6,ink)
end

-- An amber shop window. The fanlight and the leaded stems share a
-- single copper hoop. The pale leaves catch the last light under the awning.
local function window(cx,spring,r,base)
  local top=spring-r
  local h=base-spring
  local span=r-5
  for x=cx-r,cx+r do
    local u=x-cx
    for y=top,base do
      local v=max(0,spring-y)
      local d=sqrt(u*u+v*v)
      local tone
      if d<=r and d>r-5 then
        local k=round(r-d)
        local rim={ink,gold[5],tea[4],gold[3],tea[1],tea[1]}
        if u<0 or v>r*.7 then rim[2],rim[3]=gold[7],gold[4] end
        tone=rim[k+1]
      elseif d<=r-5 then
        local t=8.5-2.1*d/span+1.6*math.cos((u+2)/7)-(y-spring)*.042
        if d>span-2 then t=t-1.6 end
        if y>base-5 then t=t-1.3 end
        if v>0 then
          local a=math.atan(u,v)*8/math.pi
          local ray=abs((a-round(a))*d*math.pi/8)
          if ray<.64 or abs(d-span*.48)<.6 then tone=tea[3]
          elseif ray<1.6 then t=t-2
          elseif d<span*.48 then t=7-d*.25
          elseif math.floor(a)%2==0 then t=t-1 end
          if v>span*.55 then t=t-1 end
        else
          local a=(u+.5)/8
          local b=(y-spring)/12
          local lace=abs(((a%1)-.5))+abs(((b+(floor(a)%2)/2)%1)-.5)
          if abs(lace-.5)<.065 then t=t-2.1
          elseif lace<.45 then t=t+.6 end
          if y<spring+4 then t=t-1 end
        end
        tone=tone or honey[min(10,max(2,round(t)))]
      end
      if tone then c:px(x,y,tone) end
    end
  end
  if h>=10 then
    for _,x in ipairs({cx-9,cx+9}) do
      flutes(x-1,spring,h,tea,{2,7,3,2})
      c:fill(x,spring+3,1,6,honey[8])
      c:fill(x-2,base-5,6,5,tea[2])
      c:fill(x-1,base-4,4,1,tea[6])
    end
    -- Stylised tea leaves, set into the centre pane.
    local y=spring+h//2
    c:grid(cx-6,y-8,{
      "......b......",
      ".....bgb.....",
      "....bggyb....",
      "....bybob....",
      ".....bgb.....",
      "b.....b.....b",
      "bb....b....bb",
      "bgob..b..bogb",
      "byyob.b.boyyb",
      ".byygbbbgogb.",
      "..bbobbbobb..",
      "....bbbbb....",
      "......b......",
      "......b......",
      ".....bgb.....",
      "......b......",
    },{b=tea[3],g=honey[5],y=honey[8],o=honey[3]})
  end
  bands(cx-r+3,spring-2,r*2-5,tea,{2,7,4,2})
  c:fill(cx-span,spring-1,span-3,1,honey[8])
  c:circle(cx,spring-1,4,tea[2],true)
  c:circle(cx,spring-1,3,gold[5],true)
  c:circle(cx-1,spring-2,2,honey[8],true)
  c:px(cx-1,spring-3,gold[8])
  trim(cx-r-1,base-2,2*r+3)
end

-- The inner wall rises uninterrupted behind the guides. Darker tones
-- in the fan and a cool shaft of light keep the traveller distinct.
local function liftWell()
  local centre=130
  for u=88,167 do
    for y=112,186 do
      local d=sqrt((u-centre)^2+(y-196)^2)
      if d>=37 then
        local t=3+floor((y-112)/23)
        if abs(u-centre)>28 then t=t-1 end
        if (u-2*y)%89<17 and y>124 then t=t+1 end
        if (u-2*y)%89<4 and y>124 then t=t-1 end
        if y<126 then t=t-1 end
        c:px(u,y,haze[max(1,min(5,t))])
      end
      if d>=36 and d<42 then
        local t=round(d)
        local colour=({1,4,5,4,3,2,1})[t-35]
        if (d*math.atan(u-centre,196-y))%10<1 then colour=2 end
        c:px(u,y,dusk[colour])
      end
    end
  end
  -- The shadow of the fixed walk falls over the spring of the arch.
  -- Each casting returns into the guide with its rivet facing out.
  for _,dir in ipairs({-1,1}) do
    local x=dir==-1 and 88 or 167
    local reach={39,39,39,36,32,28,24,21,18,16,14,12,11,10,9,8,7,6,5,5,4,4,3,3}
    flutes(x-(dir==1 and 2 or 0),139,29,dusk,{1,5,2})
    for j,w in ipairs(reach) do
      local function rib(n,t)
        c:line(x,115+j,x-dir*n,115+j,t)
      end
      rib(w+1,dusk[1])
      rib(w,tea[4])
      rib(reach[j+1] or 2,tea[5])
      rib(reach[j+2] or 1,tea[2])
      rib(reach[j+3] or 0,dusk[2])
    end
    local pivot=x-dir*5
    c:circle(pivot,121,3,dusk[1],true)
    c:circle(pivot,121,2,tea[4],true)
    c:px(pivot-1,120,tea[7])
    c:px(pivot,121,tea[2])
  end
end
local function rightBay()
  -- A second row of amber panes glows above the lower awning.
  window(203,73,23,95)
  window(203,140,23,150)
  window(203,185,23,216)
  for _,y in ipairs({58,122,173}) do
    for _,x in ipairs({177,226}) do
      local h=y==173 and 41 or 27
      flutes(x,y,h,tea,{1,6,4,1})
      for j=5,h-3,13 do
        c:fill(x,y+j,4,3,tea[1])
        c:fill(x,y+j+1,4,1,gold[4])
        c:px(x+1,y+j+1,gold[7])
      end
    end
  end
  for _,y in ipairs({92,216}) do
    cornice(176,y+1,55)
    local height=y==92 and 3 or 7
    flutes(178,y+9,height,stone,{1,9,7,4})
    flutes(222,y+9,height,stone,{1,8,7,4})
    for x=182,212,15 do
      c:fill(x,y+9,10,height,stone[4])
      c:fill(x+1,y+9,10,height-1,stone[5])
      c:fill(x+3,y+10,7,1,stone[7])
    end
  end
  cornice(177,224,55)
end

-- Tea tins stand in the shade of the shelves. Keep the vendor's
-- shoulders and saucer clear of anything at the back of the top hatch.
local function tin(x,y,h,tone)
  local t=y-h
  c:fill(x,t,8,h,ink)
  flutes(x+1,t+1,h-2,tone,{3,5,4,4,3,2})
  bands(x+1,t,6,tea,{6,4})
  c:fill(x+2,t,2,1,tea[8])
  c:fill(x+1,y-2,6,1,tea[5])
  c:fill(x+3,y-5,2,2,tea[7])
end
local function recess(top,base)
  c:fill(20,top,60,base-top,dusk[1])
  for x=23,77,9 do
    local h=base-top
    c:fill(x,top,8,h,dusk[3])
    c:fill(x,top,1,h,dusk[4])
    c:fill(x+4,top+9,1,8,dusk[2])
    c:fill(x+2,base-15,1,9,dusk[4])
  end
  -- Architrave and hatch return.
  for _,dir in ipairs({1,-1}) do
    local x=dir==1 and 20 or 80
    for j,w in ipairs({24,19,15,12,10,9,8,7,6,6,5,5,4,4,3,3}) do
      c:line(x,top+j,x+w*dir,top+j,dusk[1])
      c:px(x+w*dir,top+j,tea[6])
      c:px(x+(w+1)*dir,top+j,tea[3])
      c:px(x+(w+2)*dir,top+j,dusk[1])
    end
  end
  flutes(72,top,base-top,tea,{1,4,3,2,1,2,1,1})
  c:fill(73,top+16,1,10,tea[5])
  c:fill(20,top,60,4,dusk[1])
end
local function teaBar()
  recess(49,104)
  recess(162,210)
  -- A narrow standing cupboard on the left of the upper serving hatch.
  flutes(39,53,51,tea,{2,5,4,1})
  for j=0,2 do
    local y=70+j*14
    tin(24,y,9+j%2,tea)
    tin(32,y,10-j,j==2 and jade or blue)
    bands(23,y,19,tea,{5,3,1})
  end
  bands(43,94,37,dusk,{1,4,3,2,1})
  -- A narrow line of reflected light on the upper shutters.
  c:fill(47,57,1,18,dusk[5])
  c:fill(54,58,1,9,dusk[4])
  c:fill(68,62,1,19,dusk[2])
  -- The lower hatch stays open for the returning cup. Warm tins and
  -- saucers bracket a brass urn on the left side of the counter.
  for i,tone in ipairs({jade,tea,tea,blue,jade}) do
    tin(24+i*8,184,9+i%3,tone)
  end
  bands(23,184,49,tea,{7,5,3,1})
  c:fill(26,184,13,1,tea[8])
  c:fill(43,184,15,1,tea[6])
  for j=0,2 do
    local y=205-j*4
    bands(54,y+1,13,blue,{4,2})
    bands(53,y,15,stone,{10,7})
    c:fill(55,y,7,1,stone[12])
    c:fill(57,y+2,7,1,stone[5])
  end
  c:grid(26,186,{
    "............iii...........",
    "...........iWygi..........",
    "............iai...........",
    "..........iiyyyii.........",
    "........iiWyggggaii.......",
    ".......iWyyyyggaauui......",
    "......ibbbbbbbbbbbbbi.iii.",
    "......iyyygggaaaaaauiiyaai",
    "iii....igyyggggaaauiggaiai",
    "iWygiiiigyWyygaaaauii..iai",
    ".iaygggigyWyyggaaauii.iagi",
    "..iuaagigyWyyggaaauiiiyai.",
    "...ibbgigyWyyggaoauiggai..",
    ".....iiigyyyyggaoauiiii...",
    ".......igyygggaooauii.....",
    "........igyggaaoooi.......",
    ".........iuaaaaaui........",
    "..........ibbbbi..........",
    "..........igggai..........",
    ".........iygggaai.........",
    "........iWyygggaai........",
    ".......ibbbbbbbbbbi.......",
    ".......iyyyyygggaai.......",
    "........iiiiiiiiii........",
  },{i=ink,b=gold[2],u=gold[2],o=gold[3],a=gold[4],g=gold[5],y=gold[6],W=gold[8]})
  c:grid(35,196,{
    "....g....",
    "..g.w.g..",
    "...aaa...",
    "..ahwha..",
    "...aga...",
    "....a....",
  },{a=gold[3],g=gold[6],h=gold[5],w=gold[8]})
  c:fill(21,210,59,22,tea[1])
  for x=22,60,19 do
    c:fill(x,213,18,18,tea[4])
    c:rect(x+1,215,16,14,tea[6])
    c:fill(x+2,216,14,12,tea[3])
    c:fill(x+3,217,13,11,tea[5])
    c:fill(x+3,218,11,1,tea[6])
    c:fill(x+4,226,11,2,tea[4])
    c:poly({{x+5,222},{x+9,218},{x+13,222},{x+9,226}},tea[2])
    c:poly({{x+6,222},{x+9,219},{x+12,222},{x+9,225}},gold[4])
    metal.rivet(c,x+8,221,brass,true)
  end
  bands(20,229,60,tea,{7,4,1})
  trim(18,210,62)
  c:fill(26,211,12,1,gold[8])
  c:fill(43,211,6,1,gold[7])
  c:fill(55,211,7,1,gold[8])
end

-- A blue flower on the white china matches the cup on the tray.
local function sign(x,y)
  for _,u in ipairs({x-12,x+12}) do
    flutes(u-1,107,19,gold,{1,5,1})
    for j=0,2 do
      c:rect(u-2,109+5*j,5,5,gold[2])
      c:px(u-2,110+5*j,gold[7])
    end
    trim(u-5,108,11)
  end
  for u=-23,23 do
    for v=-23,23 do
      local d=sqrt(u*u+v*v)
      if d<=23 then
        local tone
        local light=(u+v)<-10 and 1 or (u+v)>10 and -1 or 0
        if d>=22 then tone=ink
        elseif d>=21 then tone=gold[6+light]
        elseif d>=20 then tone=gold[4+light]
        elseif d>=19 then tone=gold[1]
        elseif d>=18 then tone=gold[5+light]
        elseif d>=17 then tone=tea[1]
        else tone=blue[light>0 and 3 or light<0 and 1 or 2] end
        c:px(x+u,y+v,tone)
      end
    end
  end
  c:grid(x-12,y-11,{
    "........W.....w.........",
    ".......W.....w..........",
    ".......Ww....w..........",
    "........W.....W.........",
    ".........W.....w........",
    ".........w....w.........",
    "........w....w..........",
    ".iiiiiiiiiiiiiiiiii.....",
    ".iWwwwwyyyyyyygggaiiii..",
    "..iWWWWWWWWWWWsDiwwgggi.",
    "..iWWWbbbWWWWsslDiiiaai.",
    "..iWWbyyybWWWslli...igi.",
    "..iWWbygybWWsslDi..iygi.",
    "...iWbyyybWsslli..iygi..",
    "...iWWbbbWssllDiiiygi...",
    "....iWWWWsslDDigggi.....",
    ".....isssllDDiiii.......",
    "......ibbbbbi...........",
    ".....iyyyyygai..........",
    ".Wwwwwwwwwwwwwwyyyyyg...",
    "..iWWWssssllllllDDai....",
    "....iiiiiiiiiiiii.......",
  },{i=ink,y=gold[6],w=gold[7],g=gold[5],a=gold[4],
     W=stone[12],s=stone[8],l=stone[7],D=stone[5],b=blue[3]})
  -- Rolled rings and an enamel stud at the lowest point of the sign.
  for _,dir in ipairs({-1,1}) do
    for j=0,4 do
      local theta=math.pi*(j+2)/16
      local u=round(x+dir*19*math.sin(theta))
      local v=round(y+20*math.cos(theta))
      c:px(u,v,gold[6])
      c:px(u,v-1,gold[3])
    end
  end
  c:grid(x-4,y+19,{
    "...iii...",
    "..iygai..",
    ".iyyygai.",
    ".iyaabbi.",
    "..igabi..",
    "...iai...",
    "....i....",
  },{i=ink,b=gold[2],a=gold[4],g=gold[5],y=gold[7]})
  for _,v in ipairs({{x-21,y},{x+20,y},{x,y-21},{x,y+20}}) do
    metal.rivet(c,v[1],v[2],brass,true)
  end
end

-- Trailing flowers catch among the metal fittings and spill down the
-- stone returns. Large sunlit sprays give way to darker buds beneath.
local function leaf(x,y,dir,k,up)
  local dy=up and -2 or 2
  c:line(x,y+1,x+dir*4,y+dy+1,green[k-2])
  c:line(x,y,x+dir*4,y+dy,green[k-1])
  c:line(x,y-1,x+dir*3,y+dy-1,green[k])
  c:line(x+dir,y-1,x+dir*2,y+dy-1,green[k+1])
end
local function flower(x,y,k)
  c:grid(x-3,y-2,{
    ".ll.ww.",
    "lwphwpd",
    ".plppdd",
    ".pdlpd.",
    "..dsd..",
  },{s=rose[1],d=rose[k-2],p=rose[k-1],l=rose[k],w=rose[k+1],h=gold[7]})
end
local function spray(x,y,r,light)
  c:ellipse(x,y+1,r,r*.75,green[1],true)
  c:ellipse(x-1,y,r-1,r*.7,green[3],true)
  leaf(x-r+1,y,-1,light-1,true)
  leaf(x-r+2,y+1,-1,light-1)
  leaf(x+r-2,y+1,1,light-2)
  leaf(x+r-2,y-2,1,light-1,true)
  leaf(x-1,y-2,1,light,true)
  leaf(x-2,y-2,-1,light+1,true)
  leaf(x,y+1,-1,light-1)
  leaf(x+1,y,1,light)
  flower(x+r-3,y+2,4)
  flower(x-r+2,y+1,5)
  if r>=6 then
    flower(x+1,y-2,6)
    leaf(x-1,y+3,-1,light)
  end
end
local function vine(x,y,dx,h,k)
  local bend=dx<0 and -3 or 3
  local path=curves.cubic({x,y},{x+bend,y+4},{x+dx-bend,y+h-5},{x+dx,y+h},h)
  c:path(path,green[1])
  for i=1,h-3,3 do
    local u,v=table.unpack(path[i])
    local dir=i%2==0 and 1 or -1
    leaf(u,v,dir,i<h*.55 and k or 3)
    if i<h-7 then
      flower(u+dir,v+2,i<h*.33 and 5 or 4)
    elseif i<h-3 then
      c:fill(u+dir,v,2,2,rose[3])
      c:px(u+dir,v,rose[5])
    end
  end
  c:px(x+dx,y+h+1,rose[4])
  c:px(x+dx-1,y+h,rose[5])
end
local function sill(x,y,w)
  c:fill(x+2,y,w-4,9,tea[1])
  bands(x+3,y+2,w-6,tea,{8,6,5,4,3,2})
  bands(x,y,w,gold,{1,6,4,1})
  c:fill(x,y,1,4,ink)
  c:fill(x+w-1,y,1,4,ink)
  for _,u in ipairs({x+4,x+w-8}) do
    flutes(u,y+4,4,gold,{1,6,4,1})
    c:px(u+1,y+4,gold[8])
  end
end
local function garden()
  -- Roof beds beside the flue and the handle.
  vine(8,38,-2,21,5)
  vine(20,41,3,11,4)
  spray(25,36,5,5)
  spray(10,38,5,5)
  spray(17,34,7,6)
  leaf(22,33,1,6,true)
  vine(248,40,2,19,4)
  vine(240,42,-1,13,5)
  spray(231,38,5,5)
  spray(245,38,6,5)
  spray(238,35,6,6)
  leaf(240,32,1,6,true)

  -- Window boxes on the gallery and at street level.
  sill(182,94,44)
  vine(237,99,-2,21,4)
  vine(227,99,-5,18,4)
  vine(214,99,3,13,5)
  vine(181,98,2,10,5)
  spray(187,93,4,5)
  spray(195,95,5,5)
  spray(208,95,4,6)
  spray(218,94,6,5)
  spray(227,93,7,6)
  spray(234,97,5,5)
  flower(201,95,5)
  leaf(202,93,1,6,true)
  leaf(213,93,1,5,true)

  vine(9,102,-2,20,5)
  vine(19,103,7,19,5)
  vine(31,103,0,10,4)
  spray(12,101,5,5)
  spray(30,102,4,5)
  spray(21,99,7,6)
  flower(14,105,4)

  sill(182,215,44)
  vine(228,215,3,13,5)
  vine(191,216,-2,10,4)
  spray(186,214,5,5)
  spray(196,216,5,5)
  spray(204,214,5,5)
  leaf(210,214,1,5,true)
  leaf(212,215,1,4,true)
  flower(212,216,4)
  spray(221,213,7,6)
  spray(229,211,4,5)
  flower(226,216,5)

  -- Loose tendrils below the two shorter awnings.
  vine(7,157,-1,23,4)
  vine(245,160,1,15,4)
  spray(245,157,5,5)
  spray(9,155,5,5)
end

-- The two hatches share one vertical shaft. Both back walls stay
-- continuous between the front guides when the tray is away.
mason(12,40,232,192,7)
entry(104,65)
entry(232,115)
liftWell()
window(51,140,23,150)
rightBay()
teaBar()
pier(17,44,60)
pier(238,44,60)
pier(17,156,76)
pier(238,156,76)
spout()
handle()
dome()
trim(14,36,228)
canopy(2,38,14,18,8,jade)
canopy(2,144,5,16,13,jade)
canopy(174,144,5,16,13,jade)
cornice(4,104,248)
guide(84)
guide(171)
sign(54,141)
garden()

-- Cast shadows end above the counter contacts. Keep all bloom inside
-- the masonry so the lights never paint across the sky or the rider.
local glass=s:layer("sunlight")
for _,p in ipairs({{203,76,29,18},{203,133,26,12},{203,190,29,26}}) do
  local x,y,w,h=table.unpack(p)
  for i=1,4 do
    glass:ellipse(x,y,w-3*i,h-2*i,warm[i],true)
  end
end
for _,p in ipairs({{15,55,59},{94,55,70},{176,55,54},{14,166,63},{179,166,61}}) do
  local x,y,w=table.unpack(p)
  for i=1,4 do
    local offset=(i-1)*2
    glass:fill(x+offset,y+offset,w-offset,2,shade[5-i])
  end
end
glass:ellipse(40,200,14,12,warm[2],true)
glass:ellipse(40,199,9,10,warm[3],true)
glass:ellipse(36,196,3,5,warm[4],true)
return s

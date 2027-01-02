-- Veyra's kite post. Static 216 × 224 elevation, looking across the street.
-- The gold wind sleeve, winged letter and winding gear all point to the launch.
-- Visual target: veyra-v3
local palette = {table.unpack((require("palette")))}
local function ramp(name, codes)
  local colors = {}
  for hex in codes:gmatch("%x+") do
    local tone = name .. (#colors + 1)
    palette[#palette+1] = {tone,"#"..hex}
    colors[#colors+1] = tone
  end
  return colors
end

-- Neighbouring gatehouses share warm limestone with blue-violet half tones.
local stone = ramp("marble", [[
  241e39 323058 424676 5a6093 777db0 989dc4 b9bbda d8cdd9 ead6cf ffe5ce fff3d4 fffef1
]])
local gold = ramp("gilt", "402039 743639 a85229 d97a24 fba825 ffda58 fff399 ffffdf")
local tile = ramp("slate", "1b224d 193266 164686 105da2 157ec5 26a9df 62ddf1 baf9fc fffef1")
local red = ramp("seal", "551e42 8e2044 b82646 e73347 ff5150 ff9274 ffdca3 fff6ca")
local wood = ramp("cherry", "241b34 40223c 5a3044 7c3c39 a05238 c67843 eca75b ffd77a")
local glass = ramp("amber", "572541 9a3c36 e56129 f68b27 ffbf32 ffdf54 fff49d fffff2")
local sky = ramp("well", "191b39 22264b 29355c 314370 3c507c 49658d 597e9d 6f98ae 9fcad2")
local steel = ramp("steel", "161730 262344 423858 665b7d 8a84a1 adaac4 d5d8e6 ffeeee")
local green = ramp("leaf", "182943 144a55 147152 459a38 95cd28 d4ee27 f7f554 fffdaa")
local pink = ramp("petal", "422458 703788 ac50b3 e66dcb ffb0dd ffe3f1 fffcf2")
local shade = ramp("shadow", "17173322 17173342 17173360 17173388 171733b2")
local glow = ramp("sunlit", "ff9a1020 ff9a1033 ffd6503f")
local ink = stone[1]
local metal = require("arcane.materials")
local brass = {gold[1],gold[2],gold[3],gold[4],gold[6],gold[7]}
local curves = require("arcane.curves")
local s = px.sprite{w=216,h=224,palette=palette}
local c = s:layer("structures")
local floor, sqrt, abs, min, max = math.floor, math.sqrt, math.abs, math.min, math.max
local function round(x) return floor(x+.5) end
local function tint(r,k) return r[min(#r,max(1,round(k)))] end
local function rows(x,y,w,r,t)
  for j,k in ipairs(t) do c:fill(x,y+j-1,w,1,r[k]) end
end
local function cols(x,y,h,r,t)
  for j,k in ipairs(t) do c:fill(x+j-1,y,1,h,r[k]) end
end
local function edge(x,y,w)
  rows(x,y,w,gold,{1,6,4,2,1})
  c:fill(x+1,y+1,w//3,1,gold[8])
  c:fill(x+2,y+2,w//4,1,gold[6])
  c:fill(x,y,1,5,ink)
  c:fill(x+w-1,y,1,5,ink)
  for u=x+3,x+w-4,14 do metal.rivet(c,u,y+1,brass,u<x+w*.6) end
end
local function block(x,y,w,h,t)
  c:fill(x,y,w,h,ink)
  for j=0,(h-2)//8 do
    local v = y+1+j*8
    for i=0,w//16+1 do
      local u = x+i*16-j%2*8
      local a,b = max(x+1,u), min(x+w-2,u+14)
      local depth = min(7,y+h-1-v)
      local k = t+(i+j)%2
      if a<=b and depth>0 then
        c:fill(a,v,b-a+1,depth,stone[k])
        c:fill(a,v,b-a+1,1,stone[k+1])
        c:fill(a,v,1,depth,stone[k+1])
        c:fill(b,v,1,depth,stone[k-2])
        if b-a>8 and depth>=5 then
          c:fill(a+2,v+1,4,1,stone[k+1])
          c:line(b-5,v+depth-1,b-2,v+depth-2,stone[k-1])
        end
      end
    end
  end
end
local function ledge(x,y,w)
  rows(x,y,w,stone,{1,11,9,8,7,5,3,1})
  for u=x+1,x+w-8,16 do
    cols(u,y+1,5,stone,{4,8})
    c:fill(u+1,y+1,6,1,stone[12])
    c:fill(u+2,y+2,3,1,stone[10])
    c:fill(u+4,y+4,3,1,stone[8])
  end
  cols(x+w-3,y+1,5,stone,{5,4,1})
  c:fill(x,y,1,7,ink)
end
local function column(x,y,h)
  for i,t in ipairs({1,7,9,10,9,8,10,11,10,8,7,5,4,1}) do
    for j=0,h-1 do
      local k = t
      if t>1 then
        if j<17 then k=k-3 elseif j<22 then k=k-1 end
        if j%15==8 then k=k-2
        elseif j%15==9 then k=k+1
        elseif j>21 and i>3 and i<10 and (i+2*j)%7>4 then k=k-1 end
      end
      c:px(x+i-8,y+j,tint(stone,k))
    end
  end
  for _,u in ipairs({x-8,x+4}) do
    cols(u,y,h,gold,{1,5,3,1})
    c:fill(u+1,y+21,1,10,gold[7])
  end
  ledge(x-10,y,21)
  edge(x-9,y+7,19)
  edge(x-9,y+h-14,19)
  ledge(x-10,y+h-8,21)
end

-- Deep bay behind the tea trolley. A broad patch of reflected sky separates
-- the two people from the darker pigeonholes under the awning.
local function arcade()
  block(13,66,119,158,7)
  c:fill(20,101,110,123,wood[1])
  for x=24,124 do
    for y=110,222 do
      local u=x-74
      local d=sqrt(u*u+min(y-197,0)^2)
      local tone
      if d<=37 then
        local k=4+(y>184 and 1 or 0)+(y>208 and 1 or 0)
        if x>98 or x<43 then k=k-1 end
        if abs(x-1.6*y+227)<14 then k=k+1 end
        tone=sky[k]
      elseif d<=44 then
        tone=sky[({1,4,2,1,3,4,2})[math.ceil(d)-37]]
      else
        local k=(x-19)%9
        tone=sky[k==0 and 1 or k==1 and 4 or 3]
        if y<119 then tone=sky[1] end
      end
      c:px(x,y,tone)
    end
  end
  for _,shape in ipairs({{38,18,8},{46,12,10},{54,8,7},{90,7,5},{95,14,9},{103,20,7}}) do
    local x,h,w=table.unpack(shape)
    c:fill(x,222-h,w,h,sky[4])
    c:fill(x+2,220-h,w-4,3,sky[4])
    c:fill(x,222-h,w,1,sky[6])
    c:fill(x+2,224-h,1,3,sky[3])
  end
  rows(37,218,75,sky,{3,5,4,3,2,1})
  -- The shelf at local x50–118 is in the passenger layer.
  c:fill(44,119,80,40,sky[2])
  c:fill(45,122,77,32,sky[3])
  for _,x in ipairs({48,71,94,117}) do cols(x,121,34,sky,{2,4,3}) end
  rows(26,153,98,sky,{2,4,3,2,1})
  for x=24,112,88 do cols(x,162,62,wood,{1,3,4,3,2,1}) end
  column(17,103,121)
end

-- The narrower stone return carries the winding gear and receives the
-- first tread of the high walk. The brass platform supplies its own edge.
local function tower()
  block(125,108,74,116,7)
  ledge(124,216,78)
  column(192,111,113)
  cols(137,113,103,wood,{1,5,3,1})
  cols(181,113,103,wood,{1,5,3,1})
  column(127,103,121)
  ledge(122,107,81)
  for _,x in ipairs({131,161}) do
    cols(x-4,82,26,steel,{1,3,6,7,5,4,3,2,1})
    edge(x-6,99,13)
    cols(x-9,103,5,gold,{1,6,4,3,2,1,5,7,6,4,3,2,1,6,4,3,2,1})
  end
end

-- Curving blue slates climb to a narrow mast. The rows overlap
-- like feathers and the gilded seams open out above the gutter.
local function roof()
  for y=22,67 do
    local f=(y-22)/45
    local spread=12+52*(.43*f+.57*f*f)
    for x=round(66-spread),round(66+spread) do
      local u=(x-66)/spread
      local v=(y-22)/5
      local a=(x-66)/(6+f*3)+.5*(floor(v)%2)
      local edgeDistance=spread-abs(x-66)
      local seam=v%1+1.5*(a-round(a))^2
      local k=5.1-1.1*u-1.45*f
      if seam>.96 or seam<.16 then k=k-1
      elseif seam<.38 then k=k+.55 end
      if (x+y*.6-68)^2+(.8*y-31)^2<74 then k=k+1.5 end
      if abs(u+.62)<.095 then k=k+.8 end
      local tone=tint(tile,k)
      if edgeDistance<.9 then tone=ink
      elseif edgeDistance<2 then tone=gold[u<0 and 8 or 6]
      elseif edgeDistance<3 then tone=gold[u<0 and 5 or 4]
      elseif edgeDistance<4 then tone=gold[2]
      elseif edgeDistance<5 then tone=ink
      else
        local rib=abs(u)*3
        local d=(rib-round(rib))*spread/3
        if d>=-1.5 and d<1.5 then
          tone=d<-.5 and ink or d<.5 and gold[u<.4 and 7 or 5] or gold[2]
        end
      end
      c:px(x,y,tone)
    end
  end
  edge(50,20,33)
  edge(2,65,129)
  rows(8,70,118,wood,{1,4,3,2,1})
  for x=11,118,13 do
    cols(x,69,7,wood,{1,6,5,3,1})
    c:fill(x+1,70,3,1,gold[6])
    c:fill(x+2,74,2,1,wood[2])
  end
end

-- Curved fanlights above squat sorting windows. The glass in the tower
-- echoes the little diamond on the house badge.
local function fan(cx,spring,r,base)
  for u=-r,r do
    for v=-r,base-spring do
      local d=sqrt(u*u+min(v,0)^2)
      if d<=r+.4 then
        local tone
        if d>=r-4 then
          local t=floor(r-d+.5)
          local shine=(u<0 or v<-r*.6) and 1 or 0
          tone=({ink,gold[5+shine*2],wood[4+shine],gold[3],wood[1]})[t+1]
        else
          local a=r-5
          local k=7.8-2.7*(d/a)^2-abs((u+2)/a)
          if v<0 then
            local angle=math.atan(u,-v)*6/math.pi
            local ray=abs((angle-round(angle))*d*math.pi/6)
            if ray<.56 or abs(d-a*.54)<.58 then tone=wood[3]
            elseif ray<1.6 then k=k-2 end
            if floor(angle)%2==1 then k=k-.8 end
            if d<a*.5 then k=k-.8 end
          else
            local x=(u+3)/6
            local y=(v+2)/11+.5*(floor(x)%2)
            local lace=abs(abs(x%1-.5)+abs(y%1-.5)-.5)
            if lace<.085 then k=k-1.6 end
            if v<6 or v>base-spring-5 then k=k-1 end
            if v>7 and v<base-spring-5 then k=k+.55*math.cos(u+v*.45) end
            if r>15 and abs(u)<5 then k=k-1 end
          end
          tone=tone or tint(glass,k)
        end
        c:px(cx+u,spring+v,tone)
      end
    end
  end
  rows(cx-r+1,spring-2,r*2-1,wood,{2,7,5,2})
  c:fill(cx-r+2,spring-1,r-2,1,glass[7])
  c:circle(cx,spring-1,3,wood[2],true)
  c:circle(cx,spring-1,2,gold[5],true)
  c:fill(cx-1,spring-2,2,1,gold[8])
  for _,dir in ipairs({-1,1}) do
    local x=cx+dir*(r//3)
    cols(x-1,spring+2,base-spring-2,wood,{2,6,3})
    c:fill(x,spring+3,1,4,glass[7])
  end
  edge(cx-r-1,base-2,2*r+3)
end

local function sortingLight()
  fan(160,146,20,179)
  c:grid(154,151,{
    "......b......",
    ".....brb.....",
    "....bryrb....",
    "...brryrrb...",
    "..brrryrrrb..",
    ".brryygyyrrb.",
    "byyyygggyyyyb",
    ".boggygyggob.",
    ".booggyggobb.",
    "..boogyggob..",
    "...bogyggb...",
    "....boygb....",
    "....boygb....",
    ".....byb.....",
    "......b......",
    ".....b.......",
    "....rrb......",
    ".....b.......",
    "......b......",
    ".....rrb.....",
    "......b......",
  },{b=wood[3],r=red[4],o=red[2],y=glass[7],g=glass[4]})
  -- A cast-iron pillar box sits under the window.
  c:fill(137,181,47,35,wood[1])
  cols(138,181,35,wood,{3,6,4,2})
  cols(179,181,35,wood,{3,6,4,2})
  for x=144,175,8 do cols(x,181,35,wood,{4,5,4,4,4,3,3,2}) end
  c:fill(143,188,35,25,ink)
  cols(144,189,23,red,{2,5,4,3})
  c:fill(148,189,29,23,red[3])
  c:fill(172,189,5,23,red[2])
  c:rect(145,190,31,20,gold[3])
  c:rect(146,191,29,18,red[1])
  c:fill(147,192,26,15,red[4])
  c:fill(148,193,2,13,red[5])
  c:fill(148,193,25,5,ink)
  c:fill(150,196,21,1,wood[3])
  edge(145,188,31)
  c:grid(154,199,{
    ".ggggggggggg.",
    "g.y.......y.g",
    "g..y.....y..g",
    "g...y...y...g",
    "g....yyy....g",
    "g...g...g...g",
    "g..g.....g..g",
    "ggggggggggggg",
  },{g=gold[5],y=gold[7]})
  rows(142,211,37,wood,{2,6,4,3,2})
end

-- Narrow pigeonholes along the shady side of the bay. A folded corner
-- and a red wafer are enough to pick out a few letters in the shade.
local function pigeonholes()
  for i=0,2 do
    for j=0,2 do
      local x,y=27+i*22,115+j*12
      if j==0 or i==0 then
        c:fill(x,y,22,12,wood[2])
        c:fill(x+2,y,18,10,wood[1])
        c:fill(x+1,y+1,1,9,wood[4])
        rows(x+1,y+10,20,wood,{5,3})
        if (j+i)%2==0 then
          rows(x+5,y+5,10,steel,{4,6,7,3,5})
          rows(x+4,y+7,13,wood,{6,5,4})
          c:fill(x+8,y+7,2,3,red[3])
        else
          c:fill(x+6,y+3,10,6,steel[6])
          c:path({{x+6,y+3},{x+10,y+6},{x+11,y+6},{x+15,y+3}},steel[3])
          c:fill(x+10,y+6,2,2,red[4])
        end
      end
    end
  end
  cols(47,126,28,wood,{2,4,2})
  cols(92,115,13,wood,{1,4,3,2})
end

-- Short red silk valance above the luggage. The striped silk has a row
-- of hanging gold tabs and flares away from the head of the arch.
local function valance(y0)
  local n=8
  local span=136
  for y=0,10 do
    local pad=round(11*(1-y/10)^2)
    for x=pad,span-1-pad do
      local u=(x-pad+.5)*n/(span-pad*2)
      local k=5.25-y*.12+1.24*math.cos((u-.29)*2*math.pi)
      local tone=tint(red,k)
      if u%1<.10 then tone=gold[y<5 and 8 or 7]
      elseif u%1<.16 then tone=gold[4]
      elseif u%1>.88 then tone=red[2]
      elseif u%1>.68 then tone=tint(red,k-.55) end
      if y==0 or x==pad or x==span-1-pad then tone=ink end
      c:px(x+3,y+y0,tone)
    end
  end
  rows(3,y0+11,span,gold,{7,2})
  for i=0,n-1 do
    local x=3+i*17
    for j=0,16 do
      local f=j/16
      local depth=round(1+5*sqrt(1-(2*f-1)^2))
      local tone=tint(red,3.8+1.05*math.cos((f-.28)*2*math.pi))
      c:fill(x+j,y0+13,1,depth,tone)
      c:px(x+j,y0+12+depth,gold[j<8 and 7 or 5])
      c:px(x+j,y0+13+depth,gold[3])
      c:px(x+j,y0+14+depth,ink)
    end
    c:fill(x+1,y0+11,4,1,gold[8])
    cols(x,y0+12,5,gold,{1,6,3})
    c:fill(x,y0+17,3,3,gold[1])
    c:px(x+1,y0+17,gold[8])
    c:px(x+1,y0+18,gold[5])
    c:fill(x+4,y0+13,4,1,red[6])
  end
  c:fill(138,y0+11,1,6,ink)
end

-- Send a sealed letter aloft. The gilded pinions are fixed to an enamel
-- roundel in front of the glazing. Slits separate the feathers.
local function mail()
  local x,y=66,66
  local wing = {
    "iiiiii.............................",
    "iyWWyyiiiiii.......................",
    ".iyyyfffffyyiiiiii.................",
    "..iyffffggggggffyyiiiiii...........",
    "...iifgggooooggggggfffyyiiii.......",
    ".....iiaaaaaaooogggggggggfyiii.....",
    ".......iiiiiiiaaaaaaooggggggffii...",
    "....iiyyyyfffiiiiiiaaaoooggfffgyi..",
    ".....iyffffgggggggiiiiaaogffggggi..",
    "......iifgggooggggggggiiagggooogi..",
    "........iiaaaoooogggggfgiggooaaai..",
    "..........iiiiiaaaaaoggigfggaaii...",
    ".........iyyfyiiiiiaaaiggggaii.....",
    "..........iyffffggiiiiiggoai.......",
    "...........iifggggggfgiioai........",
    ".............iiaaaoggggoai.........",
    "...............iiiaaooaii..........",
    "..................iiiiii...........",
  }
  local feather={i=ink,W=gold[8],y=gold[7],f=gold[6],g=gold[5],o=gold[4],a=gold[2]}
  for _,dir in ipairs({-1,1}) do
    for v,line in ipairs(wing) do
      for u=1,#line do
        local tone=feather[line:sub(u,u)]
        if tone then c:px(x+dir*(51-u),y-15+v-floor((34-u)/6),tone) end
      end
    end
  end
  for u=-25,25 do
    for v=-25,25 do
      local d=sqrt(u*u+v*v)
      if d<=24.6 then
        local glint=u+v<-12 and 1 or u+v>10 and -1 or 0
        local tone
        if d>=23.5 then tone=ink
        elseif d>=22.5 then tone=gold[6+glint]
        elseif d>=21.5 then tone=gold[4+glint]
        elseif d>=20.5 then tone=gold[1]
        elseif d>=19.5 then tone=gold[5+glint]
        elseif d>=18.5 then tone=ink
        else
          local ray=floor(math.atan(v,u)*16/math.pi)
          tone=tint(tile,1.9+glint*.7+.7*(ray%2))
        end
        c:px(x+u,y+v,tone)
      end
    end
  end
  for i=0,7 do
    local a=i*math.pi/4
    local u,v=x+round(22*math.cos(a)),y+round(22*math.sin(a))
    c:circle(u,v,1.7,gold[1],true)
    c:circle(u,v,1,gold[4],true)
    c:px(u,v-1,gold[8])
    c:px(u-1,v,gold[6])
  end
  -- Rolled edges on the envelope and a crimson wax wafer.
  c:fill(x-14,y-9,29,20,ink)
  c:fill(x-13,y-8,27,17,stone[10])
  c:fill(x-13,y-8,27,2,stone[12])
  c:fill(x-12,y+7,25,2,stone[8])
  for _,dir in ipairs({-1,1}) do
    for j=0,11 do
      local u=x+dir*(13-j)
      local t=round(j*.7)
      c:fill(u,y+7-t,1,t+1,stone[10])
      c:px(u,y+7-t,stone[6])
      c:px(u,y+8-t,stone[12])
      c:px(u,y-5+t,stone[5])
      c:px(u,y-6+t,stone[9])
      c:px(u,y-7+t,stone[12])
    end
  end
  c:grid(x-5,y-3,{
    "...iiiii...",
    "..iryyffi..",
    ".iryyffrri.",
    ".iyffrrrri.",
    ".iyfrorrai.",
    ".ifrrrrrai.",
    ".irrrraai..",
    "..iaaaaii..",
    "...iiriari.",
    "...iriiria.",
    "..iai..iii.",
    "..ii.......",
  },{i=red[1],a=red[2],r=red[4],f=red[5],y=red[6],o=gold[7]})
  c:grid(x-6,y+11,{
    "....g...g....",
    "...gg.g.gg...",
    ".gg..gyg..gg.",
    "....gyyyg....",
    ".....gyg.....",
    "......g......",
  },{g=gold[5],y=gold[7]})
end

-- The amber wind sleeve pulls hard to the east. Brass line keeps the
-- throat open. The warm bands narrow into a tail above the reel.
local function windsock()
  cols(64,5,16,gold,{1,7,5,2,1})
  c:circle(66,4,3,ink,true)
  c:circle(66,4,2,gold[5],true)
  c:fill(65,3,2,1,gold[8])
  edge(58,16,17)
  c:path({{68,10},{82,3},{82,17},{68,10}},ink)
  c:path({{69,10},{81,4}},gold[7])
  c:path({{69,10},{81,16}},gold[4])
  metal.rivet(c,65,9,brass,true)
  for i=0,58 do
    local f=i/58
    local height=round(14-9*f)
    local rise=round(3+2*(math.sin(.125*i)-.24*math.sin(.25*i))+6*f)
    local pale=(i>=7 and i<=13) or (i>=25 and i<=29) or (i>=41 and i<=44)
    for j=0,height do
      local v=j/height
      local k=6.9-4.1*v+.96*math.sin(v*math.pi*2)+.39*math.cos(.23*i)
      local tone=pale and tint(stone,k+4.4) or tint(gold,k)
      if j==0 or j==height or i==58 then tone=gold[1] end
      if j==1 then tone=pale and stone[12] or gold[8] end
      c:px(82+i,rise+j,tone)
    end
  end
  cols(81,3,15,gold,{1,7,4,2})
  c:fill(82,2,3,1,gold[1])
  c:fill(82,17,2,1,gold[1])
  c:fill(82,4,1,6,gold[8])
end

-- Laminated spool rims and matching collars on the vertical spindle.
local function collar(cx,y,w)
  local left=cx-w//2
  c:fill(left,y+1,w,7,ink)
  c:fill(left+1,y,w-2,9,ink)
  for u=2,w-3 do
    local f=u/(w-1)
    local k=f<.1 and -.6 or f<.3 and 1 or f>.78 and -1 or 0
    if abs(f-.2)<.05 or abs(f-.7)<.03 then k=k+1 end
    for j,t in ipairs({6,4,3,5,4,3,2}) do
      c:px(left+u,y+j,tint(gold,t+k))
    end
  end
  for x=left+5,left+w-5,10 do
    metal.rivet(c,x,y+4,brass,true)
  end
end

-- Cut through the gear between the spokes. A pale tooth gives way to a
-- shadow on the next step down the right side of the wheel.
local function pinion(x,y,r,teeth)
  for v=-r,r do
    for u=-r,r do
      local angle=math.atan(v,u)/(2*math.pi)
      local d=sqrt(u*u+v*v)
      local outer=(angle*teeth+.25)%1<.5 and r or r-2
      local k=round(1.45*(-u-v)/r)
      if d<=outer+.35 and (d>r-5.8 or abs((angle*5+.5)%1-.5)*d<1.6) then
        local tone=tint(gold,4+k)
        if d>outer-.9 or abs(d-r+5)<.8 then tone=ink
        elseif d>outer-1.6 or abs(d-r+3.7)<.7 then tone=tint(gold,5+k) end
        c:px(x+u,y+v,tone)
      end
    end
  end
  c:circle(x,y,5,ink,true)
  c:circle(x,y,4,gold[3],true)
  c:circle(x-1,y-1,3,gold[6],true)
  c:circle(x,y,2,steel[2],true)
  c:fill(x-1,y-1,2,1,steel[6])
end

local function coil()
  local cx=135
  -- Load posts and relief in the cast base.
  cols(121,87,20,steel,{1,3,6,5,3,2,1})
  cols(145,84,20,steel,{1,4,6,5,3,2,1})
  edge(116,102,40)
  cols(126,27,73,steel,{1,4,6,7,8,7,5,4,4,5,6,4,3,3,2,2,1,1})
  collar(cx,26,24)
  c:ellipse(cx,25,8,4,ink,true)
  c:ellipse(cx,25,7,3,gold[4],true)
  c:ellipse(cx-2,24,4,2,gold[6],true)
  c:fill(cx-4,23,4,1,gold[8])
  edge(125,25,21)
  -- A dark blue clevis carries a smaller pulley over the eastern flange.
  c:poly({{145,37},{169,37},{184,48},{185,58},{162,91},{144,90}},ink)
  c:poly({{147,38},{168,38},{183,49},{184,58},{161,89},{148,89}},tile[3])
  c:poly({{153,42},{167,42},{178,50},{179,57},{159,84}},tile[1])
  c:path({{149,39},{168,39},{181,49}},gold[6])
  c:path({{185,53},{184,58},{161,90}},gold[3])
  c:path({{183,54},{182,58},{160,89}},gold[5])
  for x=159,171,8 do metal.rivet(c,x,40,brass,true) end

  -- Thread packed on the core in alternate lays. The red tracer follows
  -- the outer winding across the darker end of the bobbin.
  for y=42,86 do
    local j=y-42
    local radius=18+round(1.3*math.sin(math.pi*j/44))
    for u=-radius,radius do
      local a=u/radius
      local t=math.asin(a)*18
      local turn=(j+.15*t)%4
      local k=9.8-3.1*(a+.28)^2
      if j<5 or j>40 then k=k-2 end
      if a<-.64 then k=k-2.1 end
      if abs(a+.35)<.19 then k=k+1.6 end
      if turn<.9 then k=k-2 elseif turn<1.8 then k=k+.65 end
      local tone=tint(stone,k)
      if turn<.84 then tone=tint(wood,k-3) end
      if abs(u)==radius then tone=wood[2] end
      c:px(cx+u,y,tone)
    end
  end
  for _,pitch in ipairs({{49,.33,1},{65,-.26,1},{74,.29,2},{59,-.34,2}}) do
    local y,slope,style=table.unpack(pitch)
    for u=-18,18 do
      local a=u/18
      local v=round(y+slope*19*math.asin(a))
      local k=5.1-1.8*(a+.28)^2
      c:px(cx+u,v+2,wood[3])
      c:px(cx+u,v+1,tint(style==1 and gold or red,k-2))
      c:px(cx+u,v,tint(style==1 and stone or red,k+(style==1 and 5 or -.7)))
      c:px(cx+u,v-1,tint(style==1 and stone or red,k+(style==1 and 6 or .7)))
    end
  end
  collar(cx,35,53)
  collar(cx,83,53)
  pinion(121,93,11,10)
  pinion(143,95,13,12)
  -- The line runs from the drum around the small pulley to the brass eye.
  c:circle(176,55,10,ink,true)
  c:circle(176,55,9,gold[5],true)
  c:circle(176,55,8,gold[2],true)
  c:circle(176,55,7,steel[2],true)
  local cord=curves.contour({
    {{117,71},{131,65},{158,50},{173,49}},
    {{173,49},{182,47},{185,55},{179,62}},
    {{179,62},{172,70},{166,77},{160,84}},
  })
  for _,p in ipairs(cord) do c:circle(p[1],p[2],2,p[1]<154 and wood[3] or ink,true) end
  for _,p in ipairs(cord) do c:circle(p[1],p[2],1.3,gold[4],true) end
  c:path(cord,stone[12])
  c:circle(176,55,5,ink,true)
  c:circle(176,55,4,gold[4],true)
  c:circle(175,54,3,gold[6],true)
  c:circle(176,55,2,steel[3],true)
  c:px(175,54,steel[7])
  -- Three recessed vents under the pulley.
  c:line(158,57,158,76,tile[4])
  for i=0,2 do
    local x=161+i*4
    local h=12-i*4
    c:fill(x,58,3,h,tile[3])
    c:fill(x,58,2,h-1,steel[1])
    c:px(x+2,58,tile[5])
  end
  -- Local (160,84) is the eye of the flying line.
  c:circle(160,84,7,ink,true)
  c:circle(160,84,6,gold[3],true)
  c:circle(159,83,5,gold[6],true)
  c:circle(160,84,4,gold[4],true)
  c:circle(160,84,3,steel[1],true)
  c:fill(157,79,4,1,gold[8])
  c:fill(155,81,1,3,gold[7])
  c:fill(158,86,3,1,gold[3])
end

-- Window boxes are bolted to the outside of the piers. Keep the long stems
-- off the two landing surfaces and the service opening clear of blooms.
local function tendril(x,y,dx,h)
  local dir=dx<0 and -1 or 1
  local path=curves.cubic({x,y},{x-3*dir,y+4},{x+dx+3*dir,y+h-9},{x+dx,y+h},h)
  c:path(path,green[1])
  for i=2,h-2,3 do
    local u,v=table.unpack(path[i])
    local bend=i%2==0 and 1 or -1
    local k=i<h*.55 and 4 or 3
    c:line(u,v+1,u+4*bend,v+3,green[1])
    c:line(u,v,u+4*bend,v+2,green[k])
    c:line(u+bend,v,u+3*bend,v+1,green[k+1])
    if i<h-5 then
      c:fill(u-1,v,3,4,pink[2])
      c:fill(u-1,v+1,2,2,pink[4])
      c:px(u-1,v,pink[k+1])
      c:px(u+2,v+2,pink[3])
    else
      c:px(u,v+1,pink[4])
      c:px(u,v+2,pink[2])
    end
  end
  c:px(x+dx,y+h+1,pink[3])
end
local function bloom(x,y,k)
  c:grid(x-3,y-2,{
    ".ll.ww.",
    "lwphwpd",
    ".plppdd",
    ".pdlpd.",
    "..dsd..",
  },{s=pink[1],d=pink[k-2],p=pink[k-1],l=pink[k],w=pink[k+1],h=gold[7]})
end
local function bouquet(x,y,k)
  c:ellipse(x,y+1,8,5,green[1],true)
  c:ellipse(x-1,y,7,5,green[3],true)
  local function leaf(u,v,dx,dy,t)
    c:line(u,v+1,u+dx,v+dy+1,green[t-2])
    c:line(u,v,u+dx,v+dy,green[t-1])
    c:line(u,v-1,u+dx,v+dy-1,green[t])
    c:line(u,v-2,u+(dx*2)//3,v+dy-2,green[t+1])
  end
  leaf(x-4,y+1,-4,-1,k)
  leaf(x-3,y-1,-3,-3,k+1)
  leaf(x-2,y-2,4,-3,k)
  leaf(x+3,y,4,-3,k)
  leaf(x+4,y,3,2,k-1)
  leaf(x+2,y,4,1,k)
  leaf(x-3,y+1,-4,3,k-1)
  leaf(x,y+2,3,3,k-1)
  bloom(x-4,y+1,5)
  bloom(x+3,y+2,4)
  bloom(x,y-2,k)
end
local function flowers()
  tendril(8,66,-2,25)
  tendril(17,68,4,15)
  bouquet(10,65,6)
  bouquet(20,68,5)
  bloom(15,62,6)

  tendril(8,107,-2,31)
  tendril(12,110,3,20)
  bouquet(10,107,5)
  bloom(6,110,6)

  tendril(202,109,4,39)
  tendril(207,110,2,25)
  tendril(190,109,1,25)
  tendril(180,111,-2,16)
  bouquet(182,108,5)
  bouquet(205,109,5)
  bouquet(195,104,6)
  bloom(199,109,6)

  tendril(132,182,-4,26)
  tendril(141,183,0,13)
  tendril(186,182,2,16)
  bouquet(138,180,5)
  bouquet(149,181,5)
  bouquet(161,182,5)
  bouquet(174,181,6)
  bouquet(183,179,5)
  bloom(156,180,6)
  bloom(167,181,6)
end

local function shadeAndLight()
  local sunlight=s:layer("sunlight")
  for _,p in ipairs({{30,83,16,14},{105,83,16,14},{160,155,25,25},{16,183,12,14}}) do
    local x,y,w,h=table.unpack(p)
    for i=1,3 do sunlight:ellipse(x,y,w-3*i,h-2*i,glow[i],true) end
  end
  -- Cool shadows under both walks. The real platforms sit in front.
  for _,p in ipairs({
    {15,72,26,3},{92,72,20,3},{13,112,112,4},
    {13,160,119,5},{169,114,30,4},{140,184,42,3}
  }) do
    local x,y,w,h=table.unpack(p)
    for i=0,h-1 do
      sunlight:fill(x+i*2,y+i*2,w-i*2,2,shade[h-i])
    end
  end
end

-- One warm lantern breaks the long western pier. Keep the opposite side
-- of the bay clear so the customer and the steam stay in silhouette.
local function lamp()
  for _,dir in ipairs({-1,1}) do
    local x=dir==1 and 29 or 113
    local arc=curves.cubic({x,193},{x+dir,175},{x+dir*6,170},{x+dir*26,165},22)
    for _,p in ipairs(arc) do c:circle(p[1],p[2],2,wood[1],true) end
    for _,p in ipairs(arc) do c:circle(p[1],p[2],1,wood[4],true) end
    c:path(arc,wood[5])
    c:circle(x,184,3,wood[1],true)
    c:circle(x,184,2,wood[5],true)
    c:px(x-1,183,gold[6])
    c:px(x,184,wood[2])
  end
  c:grid(8,171,{
    "........ii.......",
    ".......iyya......",
    ".......iyai......",
    ".....iiyyyii.....",
    "...iiyyggggaai...",
    "..iyyffggggaaai..",
    "iiiyyyyggggaaaaii",
    "iywwwwyffffgggabi",
    ".ibbbbabbbbbbbbi.",
    "..iybggyywhgbgi..",
    "..ifbyywwwwybai..",
    "..igbywwwwwwbai..",
    "..igbywwwwwwbai..",
    "..igbyywwwwybai..",
    "..igbgyyyyygbai..",
    "..iabaggffgabbi..",
    ".iiyyyyyygggaaai.",
    ".iggggaaaaaaabbi.",
    "..iiiiibbbiiiii..",
    "......iyyyi......",
    ".......iga.......",
    "........i........",
  },{i=ink,b=gold[2],a=gold[3],g=gold[4],f=gold[5],y=gold[6],h=gold[7],w=gold[8]})
end

arcade()
tower()
sortingLight()
fan(30,83,14,94)
fan(67,83,14,94)
fan(105,83,14,94)
roof()
pigeonholes()
edge(10,90,120)
valance(93)
mail()
windsock()
coil()
lamp()
shadeAndLight()
c=s:layer("blossom")
flowers()
return s

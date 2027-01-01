-- Keelward. A fortified head for the old mountain roads. Side elevation,
-- 160 × 160. The Company lamps stay lit in the winter sun.
-- Visual target: keelward-v1
local palette = {table.unpack((require("palette")))}
local function ramp(name,shades)
  local colors = {}
  for i,hex in ipairs(shades) do
    colors[i] = name..i
    palette[#palette+1] = {colors[i],"#"..hex}
  end
  return colors
end
local stone = ramp("stone",{
  "211d37","282742","343454","414166","535277","666186",
  "7f7496","9f88a1","ba9eaa","ddbbb7","ffdfc5",
})
local oak = ramp("oak",{
  "241c32","382237","522d40","73404a","8d4e4a",
  "a9634b","c47d56",
})
local blue = ramp("indigo",{
  "1c1933","252848","2c3057","353969","40457c","4a5495","6069a6","838ac1",
})
local snow = ramp("frost",{"535589","767db3","a0afe1","cad9ff","e7f2ff","fffefa"})
local gilt = ramp("gold",{
  "623344","914338","b85b37","ce6a35","e99842","ffba54","ffde8a","fffcdf",
})
local lamp = ramp("lamp",{"da5c2a","ff8b38","ffd652","fff28e","ffffcf"})
local blush = ramp("glaze",{
  "3c2438","56324c","70425a","854e62","955d68","b97066",
  "cd8372","df9478","f1ab80","ffc48b","ffdfb1",
})
local shade = ramp("tunnel",{
  "171629","1f1c34","24203b","2a2746","312d4f","393658","454366","555079",
})
local s = px.sprite{w=160,h=160,palette=palette}
local c = s:layer("structures")
local abs, min, max = math.abs, math.min, math.max
local function round(x) return math.floor(x+.5) end
local function dot(x,y,t) c:px(x,y,t) end
local function line(x,y,r,b,t) c:line(x,y,r,b,t) end
local function box(x,y,w,h,t) c:fill(x,y,w,h,t) end
local function rows(x,y,w,...)
  for i,t in ipairs({...}) do box(x,y+i-1,w,1,t) end
end
local function poly(t,...)
  local p,coords = {},{...}
  for i=1,#coords,2 do p[#p+1]={coords[i],coords[i+1]} end
  c:poly(p,t)
end
local function stud(x,y,bright)
  box(x-1,y-1,3,3,oak[1])
  box(x-1,y-1,2,2,bright and gilt[5] or gilt[2])
  dot(x-1,y-1,bright and gilt[8] or gilt[6])
  dot(x,y,gilt[1])
end

-- Irregular cuts in the slate. Let the pink bevels turn cool blue where
-- the eaves cover the wall. A few chips interrupt each long arris.
local function block(x,y,w,h,t)
  local n = (13*x+71*y+5*w)%31
  local r,b = x+w-1,y+h-1
  box(x,y,w,h,stone[t])
  box(x+1,y,w-2,1,stone[t+1])
  box(x,y+1,1,h-2,stone[t+1])
  box(x+1,y,2+n%4,1,stone[t+2])
  box(r-1,y+1,2,h-2,stone[t-1])
  box(x+2,y+2,2+n%6,1,stone[t+1])
  box(x+2,b,w-2,1,stone[t-1])
  box(r-5,b-1,5,1,stone[t-1])
  box(r,y+1,1,h-2,stone[t-2])
  dot(x,b,stone[t-2])
  dot(r,b,stone[2])
  if n%3~=2 then
    line(x+1,b-2,x+3,b-4,stone[t-1])
    dot(x+3,b-3,stone[t+1])
    dot(x+3,b-1,stone[t-1])
  end
  if n%2==0 then
    local u = x+w//2+n%3
    box(u,y,2,1,stone[t-1])
    dot(u+1,y+1,stone[t+1])
    box(r-3,y,4,1,stone[t-1])
  end
  if w>20 then
    local u=x+6+n%11
    line(u-2,y+2,u+1,y+2,stone[t+1])
    line(u,y+4,u+3,y+3,stone[t-1])
    line(u+2,y+4,u+3,y+4,stone[t+1])
    box(x+2,b-1,w//4,1,stone[t-1])
    line(r-4,b-2,r-2,b-4,stone[t-1])
  end
end

-- A round, snow-capped crown with a projecting lip, supported by fifteen
-- separate wedge stones. Their joints converge on the tunnel opening.
local cx,cy = 79.5,108
local function crown(x,r) return cy-round(math.sqrt(r*r-(x-cx)^2)) end
local wedge = {6,7,8,7,8,9,8,9,8,7,8,7,6,6,5}
for x=19,140 do
  local top = crown(x,74)
  box(x,top,1,cy-top,blue[1])
  for y=top,cy-1 do
    local u,v=x-cx,cy-y
    local d = math.sqrt(u*u+v*v)
    local a = math.atan(u,v)*15/math.pi
    local k = round(a)
    local joint=(a-k)*d*math.pi/15
    local edge = d*math.pi/30-abs(joint)
    local t
    if d>65 then
      local n = d>72 and 3 or d>71 and 8 or d>70 and 6 or
                d>67 and 5 or d>66 and 3 or 1
      if x>=108 then n=n-1 end
      dot(x,y,blue[max(1,n)])
    elseif d>=45 then
      t = wedge[k+8]
      if d>64 or edge<.60 or d<46 then t=1
      elseif d>61 then t=3
      elseif d>60 then t=5
      elseif d<48 then t=3
      elseif d<49 then t=t-2
      elseif edge<1.6 then t=t+(joint<0 and 1 or -2)
      elseif d>59 then t=t+2
      elseif d<51 then t=t-1
      elseif d<52 then t=t+1
      elseif k==0 then t=t+1
      elseif edge<3 and d>54 then t=t-1
      elseif d>57.5 and joint<=0 then t=t+1
      elseif d>53 and d<56 and abs(joint+1)<.9 then t=t-1 end
      -- Warm light grazes the bevels nearest the lamps.
      local r=(abs(u)-60)^2+(y-85)^2
      if t>2 and r<265 then dot(x,y,blush[t])
      else dot(x,y,stone[t]) end
    end
  end
end
-- Snow drifts higher against the shield. The sunny edge sits above a
-- broken blue lip which gathers into narrow, uneven teeth in the shade.
local function icicle(x,y,h)
  box(x-1,y,3,2,snow[3])
  box(x,y,2,h-1,snow[2])
  line(x,y,x,y+h-1,snow[4])
  line(x,y,x,y+h//2,snow[6])
  dot(x+1,y+2,snow[3])
  dot(x,y+h-1,snow[5])
end
for x=24,135 do
  local y=crown(x,74)
  local wind=round(1.3*math.sin(.21*x)+.6*math.cos(.59*x))
  local top=y-5-wind
  local base=y+round(.8*math.sin(.54*x)+.54*math.sin(.19*x))
  if x>100 then top=top+1 end
  box(x,top,1,base-top+2,snow[3])
  box(x,top,1,base-top,snow[5])
  box(x,top,1,max(1,base-top-(x>97 and 3 or 1)),snow[6])
  if x%19<7 then dot(x,base,snow[4]) end
  dot(x,base+2,snow[1])
  if x%13>=4 then dot(x,crown(x,66),blue[x<80 and 7 or 5]) end
end
for _,q in ipairs({{34,7},{37,4},{43,8},{48,4},{106,5},{110,10},{112,6},{116,4},{126,9}}) do
  icicle(q[1],crown(q[1],74)-1,q[2])
end

-- The open passage falls into shade under the lintel. Cold light from
-- the snow picks out the boots of a traveller standing at the threshold.
box(30,cy,100,160-cy,blue[1])
for y=103,159 do
  for x=44,115 do
    local dx,dy = abs(x-cx),max(0,128-y)
    local d = math.sqrt(dx*dx+dy*dy)
    local v = 2+(y-115)/13+(y>146 and (y-146)/8 or 0)
    if d>27 then v=v-3
    elseif d>24 then v=v-1
    elseif d>22 then v=v-2
    elseif d>20 then v=v-1 end
    if y>140 and dx>8 then v=v+(y//2)%2*.45 end
    dot(x,y,shade[max(1,min(8,round(v)))])
  end
end
for _,x in ipairs({54,105}) do
  box(x-2,123,5,17,shade[2])
  box(x-1,126,3,5,gilt[1])
  box(x,126,1,4,gilt[4])
  box(x,127,1,2,gilt[6])
  box(x-1,132,3,1,oak[4])
  box(x-1,141,3,1,shade[4])
end

-- A rib of bent oak holds the fan of dark planks above the crossbeam.
for y=62,107 do
  for x=34,125 do
    local dx,dy=x-cx,cy-y
    local d = math.sqrt(dx*dx+dy*dy)
    local angle = math.atan(dx,dy)*18/math.pi
    local joint = abs(angle-round(angle))
    if d<46 and (y<103 or d>=38) then
      local t
      if d>44 or d<40 and d>38 then t=1
      elseif d>39 then
        t=d<41 and 3 or d>43 and 4 or 5
        if d<42 and d>=41 then t=t+1 end
        if joint<.08 then t=2 end
        if dx>14 then t=t-1 end
      else
        t=joint>.39 and 1 or joint>.23 and 4 or 3
        if d>36 then t=t-1 end
      end
      dot(x,y,oak[max(t,1)])
    end
  end
end
for _,i in ipairs({-6,-4,-2,2,4,6}) do
  local a=(i+.5*(i<0 and 1 or -1))*math.pi/18
  stud(round(cx+42*math.sin(a)),round(cy-42*math.cos(a)),i<0)
end
for _,dir in ipairs({-1,1}) do
  local x=dir==-1 and 44 or 115
  for u=0,15 do
    local j=x-dir*u
    local y=111-u
    box(j,y,1,8,oak[1])
    box(j,y+1,1,5,oak[3])
    box(j,y+4,1,2,oak[4])
    dot(j,y+5,oak[6])
  end
  box(x-5,99,11,61,oak[1])
  box(x-4,102,8,58,oak[3])
  box(x-4,106,5,54,oak[5])
  box(x-4,106,1,52,oak[7])
  box(x+1,115,2,33,oak[4])
  box(x+1,121,1,12,oak[5])
  box(x-2,114,1,10,oak[4])
  box(x-2,127,1,11,oak[6])
  box(x-3,135,1,13,oak[4])
  for _,y in ipairs({109,139,145}) do
    rows(x-5,y,11,oak[1],gilt[4],oak[4],oak[3],oak[1])
    stud(x,y+2,y~=139)
  end
  box(x-5,151,11,9,stone[1])
  box(x-4,151,8,8,stone[4])
  box(x-4,151,1,6,stone[6])
  line(x-4,151,x+3,151,stone[7])
end
rows(34,94,92,oak[1],oak[7],oak[4],oak[5],oak[5],oak[4],oak[4],oak[3],oak[2],oak[1])
for _,x in ipairs({44,115}) do
  box(x-4,93,9,11,oak[1])
  box(x-3,94,7,9,gilt[1])
  box(x-3,94,6,8,gilt[3])
  line(x-3,94,x+3,94,gilt[6])
  line(x-3,94,x-3,100,gilt[5])
  stud(x,98,true)
end

-- Socket for the two states of the travelling sign. Leave the enamel
-- face unmarked at (80,89) for the separate 40 × 24 game marker.
for x=53,106 do
  local top=crown(x,37)
  local d = abs(x-cx)
  local y=top+max(0,round((d-22)*.9))
  box(x,y,1,103-y,oak[1])
  if d<25 then box(x,y+1,1,100-y,blue[4]) end
  if d<24 then
    box(x,y+1,1,2,blue[6])
    dot(x,y+1,d<3 and gilt[6] or gilt[d<17 and 4 or 3])
    box(x,y+4,1,96-y,blue[3])
    dot(x,100,gilt[2])
  end
end
for _,x in ipairs({55,104}) do
  stud(x,95,true)
end

-- Recessed enamel on a cast backplate. A narrow, polished edge on the
-- left breaks for the lamp's brackets and runs down to the pendant.
local function backplate(x)
  for u=-9,9 do
    local v=abs(u)
    local y = 62+round(v*.6)+max(0,v-6)
    local b = 127-v
    box(x+u,y,1,b-y+1,stone[1])
    if v<9 then
      box(x+u,y+1,1,b-y-2,gilt[u<0 and 5 or 2])
      dot(x+u,y+1,gilt[u<1 and 7 or 5])
      dot(x+u,b-2,gilt[3])
    end
    if v<8 then
      box(x+u,y+3,1,b-y-6,blue[2])
      dot(x+u,b-3,gilt[v<2 and 7 or 5])
    end
    if v<7 then
      box(x+u,y+4,1,b-y-9,blue[5])
      box(x+u,102,1,7,blue[3])
      if u==-5 then box(x+u,y+7,1,37,blue[7]) end
      if u>2 then box(x+u,108,1,b-114,blue[4]) end
    end
  end
  poly(blue[1],x,107,x-4,113,x,121,x+4,113)
  poly(gilt[3],x,108,x-3,113,x,119,x+3,113)
  line(x,109,x-2,113,gilt[7])
  line(x-2,113,x,116,gilt[5])
  box(x,111,1,5,blue[2])
  dot(x,112,blue[8])
end
local function lantern(x)
  -- The leftmost pane reflects the sun. Under the brass hood the wick
  -- is almost white, with a second, dimmer core behind the centre bar.
  c:grid(x-9,66,{
    "........iii........",
    ".......iHhri.......",
    ".......ihgri.......",
    "........iri........",
    ".......ihgbi.......",
    "......iHhgari......",
    "....iiHgabgarri....",
    "...iHhhabbgabari...",
    "..iHgghahabgabari..",
    ".iHgaghhabagabbbri.",
    "ihgaghhhgbaagaabbri",
    "irrrrrrooooorrrrrri",
    "ighhHHhhhhgghgaabbi",
    "irghgagggabgaggaari",
    ".irrooooyyoooooori.",
    ".ibgflagyywgafobri.",
    ".ibgyahwwwyhgyogri.",
    ".ibgyahwwwyhgyogri.",
    ".ibgyahwwwyhgyogri.",
    "..rgyahwwwyhgyori..",
    "..rgyahwwwyhgyori..",
    "..rgyahwwwyhgyori..",
    "..rgfagwwwyhgfari..",
    "..rbgagyyyhggaari..",
    "...rbaoofyoaabri...",
    "...ibgggaagggbbi...",
    "..iHhhghghggabbri..",
    "..ibgaabbabbbbari..",
    "...irrbhgaabbrri...",
    ".....irgghbbri.....",
    "......irggbri......",
    ".......irbri.......",
    "......ihggari......",
    "......igabbri......",
    ".......irrri.......",
  },{
    i=oak[1],r=gilt[1],b=gilt[3],a=gilt[5],g=gilt[6],h=gilt[7],H=gilt[8],
    o=lamp[1],l=lamp[2],f=lamp[3],y=lamp[4],w=lamp[5],
  })
end

-- Two square bridge piers with spreading footings.
local function drift(x,y,w,h)
  for i=0,w-1 do
    local rise = 1+round((h-1)*(1-abs(i*2/(w-1)-1)^2)+.55*math.sin((x+i)*.91))
    local j=x+i
    box(j,y-rise,1,rise,snow[4])
    box(j,y-rise,1,max(1,rise-1),snow[6])
    if i<w-2 and j%8<3 then dot(j,y,snow[3]) end
    if i>w-3 then dot(j,y-1,snow[4]) end
  end
end
local function cap(x)
  box(x-10,32,21,14,stone[1])
  block(x-9,33,19,12,7)
  -- The old copper stake at the top of the pillar has a brass point.
  box(x-3,26,7,9,oak[1])
  box(x-2,27,5,7,gilt[3])
  line(x-1,27,x-1,32,gilt[6])
  dot(x-2,27,gilt[7])
  rows(x-5,25,11,gilt[1],gilt[7],gilt[3],gilt[1])
  poly(oak[1],x,15,x-4,22,x-3,25,x+3,25,x+4,22)
  poly(gilt[3],x,16,x-3,22,x-2,24,x+2,24,x+3,22)
  poly(gilt[6],x,16,x-3,22,x,23,x+1,22)
  line(x,17,x-2,21,gilt[8])
  dot(x,22,gilt[7])
  dot(x+2,21,gilt[5])
  rows(x-10,33,21,oak[2],gilt[6],gilt[3],oak[2])
  rows(x-11,36,23,stone[2],stone[9],stone[7],stone[4])
  drift(x-11,34,10,3)
  drift(x+3,34,8,x==19 and 2 or 4)
  for _,u in ipairs({x-6,x,x+6}) do
    box(u-1,39,4,6,stone[4])
    line(u-1,39,u-1,43,stone[6])
    line(u,39,u,43,stone[8])
    line(u-1,44,u+2,44,stone[9])
  end
  rows(x-14,51,29,stone[3],stone[6],stone[4])
  drift(x-16,47,19,x==19 and 5 or 3)
  drift(x+2,47,15,x==19 and 3 or 6)
  if x==19 then
    icicle(x-14,46,9)
    icicle(x-11,47,6)
    icicle(x+6,46,4)
  else
    icicle(x+14,46,12)
    icicle(x+10,46,6)
    icicle(x-8,46,7)
  end
end
for _,x in ipairs({19,140}) do
  local light=x==19 and 1 or 0
  box(x-11,48,23,112,stone[2])
  for i=0,8 do
    block(x-10,52+10*i,21,9,5+light+i%3)
  end
  for i=0,3 do
    block(x==19 and 21 or 121,109+12*i,18,11,7+light-i%2)
  end
  box(x-14,135,29,25,stone[1])
  block(x-13,136,27,9,7+light)
  block(x-13,146,27,9,6+light)
  rows(x-15,154,31,stone[2],stone[9],stone[7],stone[6],stone[5],stone[2])
  rows(x-14,130,29,stone[2],stone[10],stone[8],stone[7],stone[5],stone[3])
  rows(x-15,46,31,stone[2],stone[10],stone[8],stone[7],stone[5],stone[3])
  rows(x-12,54,25,stone[9],stone[6],stone[4],stone[2])
  cap(x)
  drift(x-14,131,12,x==19 and 3 or 2)
  drift(x+6,131,9,2)
  drift(x-14,155,8,2)
  drift(x+1,155,15,x==19 and 2 or 4)
  backplate(x)
  for _,u in ipairs({x-10,x+10}) do
    line(u,77,u,93,blush[u<x and 8 or 6])
    line(u,82,u,88,blush[u<x and 10 or 8])
  end
  for _,u in ipairs({x-7,x+7}) do
    line(u,76,u,82,blush[3])
    line(u,86,u,94,blush[4])
  end
  lantern(x)
end

-- A swept wing on each side of the escutcheon echoes the travel
-- semaphore. The lower feather just brushes the snow on the eaves.
for _,dir in ipairs({-1,1}) do
  for j=2,0,-1 do
    local span=39-j*5
    for u=14,span do
      local x=dir<0 and 79-u or 80+u
      local d=(u-14)/(span-14)
      local top=round(22+7*j-8*d*d)
      local endcut=max(0,u-span+5)
      local h=10-endcut
      box(x,top,1,h,oak[1])
      if u~=span then
        box(x,top+1,1,h-2,gilt[3])
        box(x,top+1,1,max(1,h-5),gilt[5])
        dot(x,top+1,gilt[(u>span-6 or u%13<3) and 8 or 7])
      end
      if h>7 then
        box(x,top+4,1,2,gilt[1])
        dot(x,top+6,gilt[6])
      end
      if h==9 or u==21 then dot(x,top+2,gilt[7]) end
    end
  end
end
-- The bright seam follows the shoulder of the convex enamel. Keep the
-- bottom of the rim in the shadow of the fan.
for x=60,99 do
  local u=x-cx
  local d=abs(u)
  local top=10+round(d*.32)
  local b=55-round(.54*d+.022*d*d+.80*max(0,d-13)^1.55)
  local width=min(5,20-round(d))
  for y=top,b do
    local rim=min(y-top,b-y,width)
    if y>28 then rim=min(rim,round(20-d-(y-28)*.16)) end
    local color
    if rim<=0 then color=oak[1]
    elseif rim==1 then color=gilt[(y<20 or u<0) and 7 or 2]
    elseif rim==2 then color=gilt[(u<1 or y<=20) and 6 or 5]
    elseif rim==3 then color=gilt[y>b-5 and 6 or 3]
    elseif rim==4 then color=blue[1]
    else
      local n=u<0 and 5 or 4
      if u<-5 then n=n+1 end
      if y<top+7 or y>b-8 then n=n-1 end
      if u+y>16 and u+y<21 then n=n+1 end
      color=blue[n]
    end
    dot(x,y,color)
  end
end
for _,x in ipairs({63,96}) do
  stud(x,19,true)
end
line(64,16,71,14,gilt[8])
line(61,20,61,24,gilt[8])
line(96,29,96,31,gilt[7])
-- A diamond finial and five chased leaves. Stagger the reflections on
-- adjacent leaves, as on the gilded fan on the bow of the steamer.
c:grid(74,1,{
  ".....ii.....",
  "....iHgi....",
  "....ihai....",
  "...iHhgri...",
  "..iHhhgbri..",
  "..ihggabri..",
  "...ighbri...",
  "....irri....",
  "..irrrrrri..",
  ".iHHhhggaai.",
  "..irabbari..",
  "...ihgari...",
},{i=oak[1],r=gilt[1],b=gilt[3],a=gilt[5],g=gilt[6],h=gilt[7],H=gilt[8]})
for _,dir in ipairs({-1,1}) do
  local half={
    "..........H",
    ".........Hh",
    ".........hg",
    ".....Hh..hg",
    "....hggg.hg",
    "....arhgahg",
    ".......gghg",
    ".......ahhg",
    ".Hhhg...ahg",
    "hggggga..ag",
    "abrrhggg..g",
    ".....ragh.g",
    ".......aghg",
    "........agg",
    ".........ag",
    "..........g",
    "..........a",
    "..........a",
    ".........hg",
    "..........a",
  }
  local metal={r=gilt[1],b=gilt[3],a=gilt[4],g=gilt[6],h=gilt[7],H=gilt[8]}
  for i,row in ipairs(half) do
    for j=1,#row do
      local t=metal[row:sub(j,j)]
      if t then
        local x=dir==-1 and 68+j or 91-j
        local y=21+i
        dot(x,y+1,blue[1])
        dot(x,y,dir>0 and t==gilt[7] and gilt[5] or t)
      end
    end
  end
end

return s

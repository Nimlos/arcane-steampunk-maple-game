-- Veyra. A vaulted road into the summer market, 96 × 132 side elevation.
-- Visual target: veyra-v3
-- The tiled cupola catches the sun. Keep the traveller's path in cool shade.
local palette = {table.unpack((require("palette")))}
local function ramp(name,shades)
  local colors = {}
  for i,hex in ipairs(shades) do
    colors[i] = name..i
    palette[#palette+1] = {colors[i],"#"..hex}
  end
  return colors
end
local stone = ramp("marble",{
  "241e39","323058","424676","5a6093","777db0","989dc4",
  "b9bbda","d8cdd9","ead6cf","ffe5ce","fff3d4","fffef1"
})
local brass = ramp("gilt",{
  "402039","743639","a85229","d97a24","fba825","ffda58","fff399","ffffdf"
})
local sky = ramp("blue",{
  "1c2753","193769","164b82","0d64a2","0d8cbe","20b6d5","66e1ec","bef9fe","fffef4"
})
local rose = ramp("clay",{
  "421f40","6e2843","952e3c","ba3c36","e85332","ff7948","ffac6f","ffdfa2","fff9df"
})
local jade = ramp("jade",{
  "1c2a43","16404a","0b5855","097469","0d9673","23b587","69e1a3","b0f3bd","fffbe1"
})
local well = ramp("arcade",{
  "18182e","20223f","292d4d","303a5c","36486a","3e5b7d","50728e","6493ae","93bed0"
})
local air = ramp("mist",{
  "214065","295879","337295","4090ac","5aafbd","8ad0d2","b9e5e2"
})
local green = ramp("leaf",{
  "182943","144a55","147152","459a38","95cd28","d4ee27","f7f554","fffdaa"
})
local bloom = ramp("petal",{
  "422458","703788","ac50b3","e66dcb","ffb0dd","ffe3f1","fffcf2"
})
local apricot = ramp("glaze",{
  "351f37","532b43","684052","875262","976078","ba7f87",
  "de988d","f6ae86","ffc687","ffda90","ffecaa","fff9df"
})
local lamp = ramp("ember",{"b73d1a","f76311","ff9e14","ffce24","fff38d","ffffe2"})
local metal = require("arcane.materials")
local curves = require("arcane.curves")
local s = px.sprite{w=96,h=132,palette=palette}
local c
local ink = stone[1]
local floor,min,max,sqrt,abs = math.floor,math.min,math.max,math.sqrt,math.abs
local function round(x) return floor(x+.5) end
local function rows(x,y,w,...)
  for i,t in ipairs({...}) do c:fill(x,y+i-1,w,1,t) end
end
local function columns(x,y,h,...)
  for i,t in ipairs({...}) do c:fill(x+i-1,y,1,h,t) end
end

local cx,spring = 47.5,78
-- The street seen through a second arch. Keep the distant houses in
-- blue shade with a break in the middle where the road slips into mist.
local function farBank()
  c:fill(29,70,38,53,air[4])
  c:fill(29,86,38,37,air[5])
  c:fill(29,94,38,29,air[6])
  c:fill(33,84,8,2,air[5])
  c:fill(38,85,5,1,air[5])
  c:fill(54,85,6,1,air[5])
  c:fill(51,93,13,1,air[6])
  c:fill(34,90,10,1,air[6])
  c:fill(37,89,4,1,air[6])
  c:fill(51,91,5,1,air[6])
  c:fill(44,95,11,1,air[7])
  c:fill(47,94,5,1,air[7])
  for _,v in ipairs({{30,94,7},{39,99,5},{55,97,5},{60,89,6}}) do
    local x,y,w=table.unpack(v)
    c:fill(x,y,w,116-y,air[4])
    c:line(x-1,y,x+w,y,air[3])
    local mid=x+w//2
    c:fill(mid,y-w+1,1,w-1,air[4])
    c:fill(mid-1,y-3,3,3,air[4])
    c:fill(x,y-1,w,1,air[4])
    c:fill(x+1,y-1,2,1,air[5])
    for u=x+1,x+w-1,3 do
      c:fill(u,y+2,1,3,air[3])
      c:fill(u,y+7,1,3,air[3])
    end
  end
  c:fill(31,111,34,11,air[5])
  for _,x in ipairs({35,42,49,56}) do
    c:fill(x,110,5,11,air[6])
    c:fill(x+1,109,3,11,air[6])
  end
  c:fill(32,107,32,1,air[5])
  for j=0,5 do
    local x=j<3 and 33+j*2 or 62-(j-3)*2
    local y=90+((j*11+3)%14)
    c:fill(x,y,1,112-y,air[2])
    c:fill(x-1,y+6,3,106-y,air[2])
  end
  c:fill(32,110,5,12,air[2])
  c:fill(37,111,3,11,air[3])
  c:fill(57,109,7,13,air[2])
  c:fill(53,115,7,7,air[3])
  rows(37,116,20,air[4],air[3],air[5],air[4],air[3],air[3])
  c:fill(43,117,6,1,air[4])
  c:fill(47,118,5,1,air[6])
end

local function passage()
  farBank()
  for x=19,76 do
    local u=abs(x-cx)
    for y=48,123 do
      local a=sqrt(u*u+max(0,spring-y)^2)
      local b=sqrt(u*u+max(0,89-y)^2)
      local tint
      if a>26 then tint=1
      elseif a>23 then
        tint=(x<48 and 3 or 4)
        if y%10==8 then tint=tint-2 end
      elseif a>22 then tint=1
      elseif b>20 then tint=2
      elseif b>18 then tint=1
      elseif b>17 then tint=4
      elseif b>16 then tint=3
      elseif b>15 then tint=1
      end
      if tint then
        if b>15 and b<=19 and y<90 then
          local t=math.atan(x-cx,89-y)*11/math.pi
          if abs(t-floor(t)-.5)<.087 then tint=1 end
        end
        c:px(x,y,well[max(1,tint)])
      end
    end
  end
  for _,x in ipairs({28,67}) do
    c:fill(x-2,90,5,31,well[1])
    columns(x-1,93,26,well[4],well[3],well[2])
    rows(x-3,90,7,well[1],well[5],well[3],well[1])
    rows(x-3,118,7,well[1],well[4],well[3],well[3],well[1])
    c:fill(x-1,97,3,7,brass[1])
    c:fill(x,98,1,4,brass[4])
    c:px(x,99,brass[6])
    c:fill(x-1,104,3,1,apricot[4])
    c:px(x,105,brass[2])
  end
  -- Two short chains tie the separate travel sign into the crown.
  for _,x in ipairs({42,53}) do
    c:fill(x-1,50,3,8,well[1])
    c:fill(x,50,1,8,brass[3])
    c:px(x,53,brass[6])
  end
  rows(22,122,52,well[1],well[4],well[6],well[3],well[5],well[5],
    well[4],well[6],well[6],well[5])
  for _,v in ipairs({{27,123,6},{39,124,14},{55,123,7},{30,126,9},
                     {52,126,14},{26,129,12},{42,130,16},{57,129,8}}) do
    local x,y,w=table.unpack(v)
    c:fill(x,y,w,1,well[7])
    c:fill(x+1,y,min(5,w-1),1,well[8])
    c:fill(x-1,y,1,2,well[3])
  end
end

local function stonework()
  c:fill(5,37,86,42,ink)
  c:fill(6,40,84,38,stone[4])
  for j=0,4 do
    for i=0,6 do
      local x=6+i*15-j%2*8
      local left,right=max(6,x),min(89,x+13)
      local y=39+j*8
      local w=right-left+1
      local n=7+(i+j)%2
      if w>0 then
        c:fill(left,y,w,7,stone[n])
        c:fill(left,y,w,1,stone[n+1])
        c:fill(left,y+1,1,5,stone[n+1])
        c:fill(right,y+1,1,6,stone[n-1])
        if w>=10 then
          c:fill(left+1,y+1,4,1,stone[n+1])
          c:fill(left+2+(j*3+i)%4,y+3,4,1,stone[n+1])
          c:fill(right-4,y+6,4,1,stone[n-1])
          c:px(right-1,y+5,stone[n-1])
        end
        if j==0 then c:fill(left,y,w,4,stone[n-3]) end
      end
    end
  end
  c:fill(6,43,1,31,stone[9])
  c:fill(89,43,1,31,stone[5])
  passage()
  local cuts={9,10,9,10,9,10,10,10,9,10,8,9,8}
  local step=math.pi/#cuts
  for x=6,89 do
    local u=x-cx
    for y=36,spring-1 do
      local v=spring-y
      local d=sqrt(u*u+v*v)
      local angle=math.atan(u,v)/step
      local k=round(angle)
      local j=(angle-k)*step*d
      local seam=.5*step*d-abs(j)
      if d<=42 then
        local color
        if d>=30 then
          local t=cuts[k+7]
          if d>=41 or d<31 then t=2
          elseif seam<.62 then t=4
          elseif d>=40 then t=11
          elseif d>=39 then t=8
          elseif d<32 then t=5
          elseif d<33 then t=t-2
          elseif seam<1.6 then t=t+(j<0 and 1 or -2)
          elseif d>37 and j<1 then t=t+1
          elseif d>34 and d<36 and j>-2 and j<1 then t=t-1
          elseif d<35 and j>1 and j<3 then t=t+1
          end
          color=stone[t]
        elseif d>=26 then
          local t=d>=29 and 1 or d>=28 and (u<0 and 7 or 5) or
                  d>=27 and 4 or 1
          color=brass[t]
        end
        if d<27 and d>=24 and seam<.6 then color=well[1] end
        if color then c:px(x,y,color) end
      end
    end
  end
end

-- A raised sunlit lip, a lavender return and a blue cast shadow.
local function ledge(x,y)
  rows(x-10,y,21,ink,stone[11],stone[9],stone[7],stone[5],ink)
  c:fill(x-10,y,1,6,ink)
  c:fill(x+10,y,1,6,ink)
  c:fill(x-9,y+1,8,1,stone[12])
  c:fill(x-9,y+2,1,2,stone[10])
  c:fill(x-7,y+2,6,1,stone[10])
  c:fill(x-5,y+3,3,1,stone[9])
  c:fill(x+6,y+1,4,1,stone[8])
  c:fill(x+6,y+2,4,1,stone[6])
  c:fill(x+6,y+3,4,1,stone[4])
  c:fill(x+6,y+4,4,1,stone[3])
end

local function collar(x,y)
  rows(x-8,y,17,ink,brass[6],brass[4],brass[2],ink)
  rows(x-7,y+1,4,brass[8],brass[6],brass[3])
  rows(x+3,y+1,4,brass[5],brass[3],brass[1])
  for _,u in ipairs({x-6,x,x+5}) do metal.rivet(c,u,y+1,brass,u<x+1) end
  columns(x-8,y,5,ink)
  columns(x+8,y,5,ink)
end

local function pier(x)
  c:fill(x-7,76,15,56,ink)
  local normals={6,10,8,7,10,11,10,10,9,8,7,8,5}
  for i,t in ipairs(normals) do
    for y=79,122 do
      local shade=y%12==7 and 2 or y%12==8 and -1 or 0
      if y<89 then shade=shade+2 end
      if i>=4 and i<=10 and y>89 then
        local vein=math.sin(.63*i+.66*y+x)
        if vein>.52 then shade=shade+1 end
        if vein<-.55 then shade=shade-1 end
      end
      if x>48 and i>6 then shade=shade+1 end
      c:px(x-7+i,y,stone[min(12,t-shade)])
    end
  end
  local trim=x<48 and 18 or 74
  columns(trim,78,54,brass[1],brass[6],brass[4],brass[1])
  c:fill(trim+1,87,1,6,brass[5])
  c:fill(trim+1,105,1,6,brass[4])
  c:fill(trim+1,110,1,1,brass[6])
  for _,y in ipairs({94,111,123}) do
    rows(trim,y,4,brass[1],brass[4],brass[1])
    c:px(trim+1,y+1,brass[7])
  end
  ledge(x,76)
  collar(x,82)
  c:fill(x-9,120,19,12,ink)
  for y=121,130 do
    local v=y==121 and -2 or y==122 and -1 or y>127 and -1 or 0
    for i,t in ipairs({8,9,9,8,8,8,8,8,7,7,7,7,6,4,5,6,4}) do
      c:px(x-9+i,y,stone[t+v])
    end
  end
  c:fill(x-7,124,5,1,stone[10])
  c:fill(x-8,125,2,1,stone[9])
  c:fill(x+1,126,3,1,stone[6])
  c:px(x,127,stone[6])
  c:line(x-4,126,x-2,124,stone[7])
  collar(x,114)
  rows(x-9,119,19,ink,stone[10],stone[7],stone[5],ink)
  rows(x-7,120,5,stone[12],stone[9])
  rows(x+5,120,4,stone[7],stone[5],stone[3])
  rows(x-10,128,21,ink,stone[9],stone[6],ink)
  c:fill(x-9,129,8,1,stone[11])
  c:fill(x+6,129,4,2,stone[4])
end

-- Enamel fish scales under five brass ribs. The sun breaks on the
-- left two panels, then the scales turn into the shadow on the right.
local function dome(glass)
  for y=11,34 do
    local w=35*sqrt(1-((36-y)/25.1)^2)
    for x=round(cx-w),round(cx+w) do
      local p=(x-cx)/w
      local dist=abs(x-cx)
      local near=p-round(p/.5)*.5
      if abs(p)>.69 then near=p-(p<0 and -.85 or .85) end
      near=near*w
      local sy=(y-10)/4.3
      local sx=(p+.01)*4.5+floor(sy)%2*.5
      local v=sy%1+(sx-round(sx))^2*1.35
      local q=6-round((p+.48)^2*1.6+(y-18)*.09)
      if v>1 or v<.23 then q=q-1 end
      if y>=30 then q=q-1 end
      local sparkle=((x-34)*.3+(y-19)*.22)^2+((y-19)*.22)^2
      if sparkle<1 then q=q+2
      elseif sparkle<3 and v<.7 then q=q+1
      elseif p>.14 and p<.27 and y<23 then q=q+1 end
      local t=glass[min(9,max(1,q))]
      if dist>=w-1.2 then t=ink
      elseif dist>=w-2.2 then t=brass[p<0 and 7 or 4]
      elseif near>=-2 and near<2 then
        if near<-1 then t=brass[1]
        elseif near<0 then t=brass[p<=0 and (y<22 and 8 or 7) or 6]
        elseif near<1 then t=brass[p<0 and 5 or 4]
        else t=brass[1] end
      elseif near>=2 and near<3 and y>16 then t=glass[max(1,q-2)] end
      c:px(x,y,t)
    end
  end
  -- Rounded ridges along the leading edge and the flash on one tile.
  for x=14,81 do
    local y=round(36-25*sqrt(1-((x-cx)/35)^2))
    c:px(x,y-1,ink)
    c:px(x,y,brass[x<43 and 7 or x<66 and 5 or 4])
  end
  columns(46,12,19,brass[1],brass[7],brass[4],brass[1])
  c:fill(47,14,1,7,brass[8])
  c:line(33,18,31,20,glass[8])
  c:grid(42,1,{
    ".....ii.....",
    "....iWgi....",
    "...iWygbi...",
    "...iygabi...",
    "....igbi....",
    ".....yb.....",
    "....iYgi....",
    "...iYyabi...",
    "..iygaaaai..",
    ".iWyygggaai.",
    "ibbbbbbbbbbi",
  },{i=ink,b=brass[2],a=brass[4],g=brass[5],y=brass[6],Y=brass[7],W=brass[8]})
  rows(10,32,76,ink,brass[6],brass[4],brass[2])
  c:fill(13,33,12,1,brass[7])
  c:fill(31,33,8,1,brass[8])
  c:fill(66,33,20,1,brass[5])
  c:fill(74,34,12,1,brass[3])
  for _,x in ipairs({18,30,47,65,77}) do
    c:fill(x-2,30,6,6,ink)
    c:fill(x-1,31,4,4,brass[4])
    rows(x-1,31,3,brass[7],brass[5],brass[4])
    metal.rivet(c,x,32,brass,x<48)
  end
  rows(2,36,92,ink,stone[11],stone[9],stone[7],stone[4],ink)
  for _,x in ipairs({2,20,38,56,74}) do
    columns(x,37,4,stone[5],stone[7])
    rows(x,37,1,stone[7],stone[5],stone[4])
    c:fill(x+2,37,9,1,stone[12])
    c:fill(x+2,38,4,1,stone[10])
  end
  columns(92,37,4,stone[4],ink)
  -- A gilded boss beneath the centre rib joins the halves of the arch.
  c:grid(41,36,{
    "iiiiiiiiiiiiii",
    "iWYYyygggggaai",
    "iyaabbbbbbabbi",
    ".igbYYygabbai.",
    ".igYWWyygabbi.",
    ".igYyggygabbi.",
    "..iyygaagabi..",
    "..iaggggaabi..",
    "..iyabbbaabi..",
    "...igyygaai...",
    "...iagaaabi...",
    "....iggbbi....",
    ".....iaai.....",
    "......ii......",
  },{i=ink,b=brass[2],a=brass[4],g=brass[5],y=brass[6],Y=brass[7],W=brass[8]})
end

local function lantern(x)
  -- Each chain hangs from a flush bronze rosette on the arch. The
  -- wick turns the adjacent stone peach on both sides of the brass.
  for u=x-11,x+11 do
    for v=65,87 do
      local color=c:get(u,v)
      if color and (u-x)^2+(v-76)^2<117 then
        local n=color:match("^marble(%d+)$") or color:match("^arcade(%d+)$")
        if n then c:px(u,v,apricot[tonumber(n)]) end
      end
    end
  end
  c:grid(x-4,51,{
    "...iii...",
    "..iYgbi..",
    ".iYgaabi.",
    "iYgbababi",
    "igbYgabbi",
    ".iagabbi.",
    "..ibabi..",
    "...ibi...",
  },{i=ink,b=brass[2],a=brass[4],g=brass[5],Y=brass[8]})
  c:fill(x-1,58,3,12,ink)
  c:fill(x,58,1,8,brass[5])
  for _,y in ipairs({59,63}) do
    rows(x-1,y,3,brass[2],brass[4])
    c:px(x-1,y,brass[7])
  end
  c:grid(x-6,64,{
    ".....iii.....",
    "....iYabi....",
    "....igabi....",
    "...iYygabi...",
    "..iYgabbabi..",
    ".iYgbagababi.",
    "iYgbagaababbi",
    "ibbbbbbbbbbbi",
    "iYgggggggaaai",
    ".brooroororb.",
    ".bofpyyypfob.",
    ".bgygWWWgygb.",
    ".bgygWWWgygb.",
    ".bgygWWWgygb.",
    ".bofpYYYpfob.",
    ".baogfgfgoab.",
    "..brrooorbb..",
    ".iYgggggaaai.",
    ".ibbbbaaabbi.",
    "...ibggabi...",
    "....igabi....",
    ".....ibi.....",
    "......i......",
  },{i=ink,b=brass[2],a=brass[4],g=brass[5],Y=brass[7],
     r=lamp[1],o=lamp[2],p=lamp[3],f=lamp[4],y=lamp[5],W=lamp[6]})
end

-- A flowering vine trails down the outside of the east lamp bracket.
-- Three sprays overlap, with little open breaks between their stems.
local function flowers()
  local function leaf(x,y,dir,k)
    c:line(x,y+1,x+dir*3,y+3,green[k-2])
    c:line(x,y,x+dir*3,y+2,green[k-1])
    c:line(x,y,x+dir*2,y+1,green[k])
    c:fill(min(x,x+dir),y,2,1,green[k+1])
  end
  local function cluster(x,y,k)
    c:grid(x-3,y-2,{
      ".tt.pp.",
      "tpptwds",
      "lwpplds",
      ".lldds.",
      "...ss..",
    },{s=bloom[1],d=bloom[2],l=bloom[k-1],p=bloom[k],t=bloom[k+1],w=bloom[k+2]})
  end
  local function stem(x,y,dx,h,light)
    local path=curves.cubic(
      {x,y},{x-1,y+4},{x+dx+2,y+h-5},{x+dx,y+h},h)
    c:path(path,green[1])
    for i=1,h-3,3 do
      local u,v=table.unpack(path[i])
      local d=i%2==0 and 1 or -1
      leaf(u,v,d,i<h*.6 and light or 3)
      if i<h-6 then cluster(u,v+1,i<h*.35 and 5 or 4) end
    end
    c:px(x+dx,y+h,bloom[4])
    c:px(x+dx-1,y+h-1,bloom[5])
  end
  stem(85,36,1,13,5)
  stem(91,37,-1,23,4)
  stem(73,35,-4,12,5)
  for _,v in ipairs({{75,35,5},{83,34,6},{88,36,5}}) do
    local x,y,r=table.unpack(v)
    c:ellipse(x,y+2,r,r-2,green[1],true)
    c:ellipse(x,y,r-1,r-2,green[3],true)
    for i=-r+2,r,3 do
      local k=i>1 and 4 or 5
      leaf(x+i,y,1,k-1)
      leaf(x+i-1,y-3+i%2,-1,k)
      leaf(x+i-1,y-4+i%2,1,k+1)
    end
  end
  leaf(82,27,1,6)
  leaf(81,28,-1,7)
  leaf(86,28,1,6)
  cluster(90,36,4)
  cluster(84,39,4)
  cluster(80,36,5)
  cluster(87,33,5)
  cluster(73,37,5)
  cluster(75,34,5)
  leaf(80,38,-1,5)
  leaf(81,39,1,4)
  leaf(82,31,-1,6)
end

local function draw(frame,tag,tiles)
  c=s:cel("structures",frame)
  stonework()
  pier(12)
  pier(83)
  dome(tiles)
  lantern(17)
  lantern(78)
  flowers()
  s:duration(frame,1000)
  s:tag(tag,frame,frame)
end
draw(1,"SkyGate",sky)
draw(2,"RoseGate",rose)
draw(3,"JadeGate",jade)
return s

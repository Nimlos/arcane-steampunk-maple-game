-- Keelward, western pie bakehouse. A cutaway at street level and the
-- serving hatch above, behind three independent decks. 352 × 224, side on.
-- Visual target: keelward-v1
local palette = {table.unpack((require("palette")))}
local function ramp(name,list)
  local colors = {}
  for i,rgb in ipairs(list) do
    colors[i] = name .. i
    palette[#palette+1] = {colors[i],"#" .. rgb}
  end
  return colors
end
local oak = ramp("oak",{
  "241b34","392238","533141","78404a","975247","b36a4e","ce8358",
  "e69f6c","ffc384","ffe5aa",
})
local board = ramp("board",{
  "302039","422d41","563952","704956","865760","a4695f","bd806b","de9e76",
})
local slate = ramp("slate",{
  "211d37","2b274a","343760","474f7a","646b9c","848cc2","acb4de","d2dffa",
})
local snow = ramp("snow",{
  "6668aa","878ad1","a4b3ea","c4d6ff","e6f4ff","fffefa",
})
local gold = ramp("gold",{
  "613042","914338","b85b37","ce6a35","e99842","ffba54","ffde8a","fffcdf",
})
local glow = ramp("fire",{
  "602b39","893835","b54a2b","da5c2a","f78030",
  "ff9e38","ffb935","ffda50","fff28e","ffffcf",
})
local berry = ramp("berry",{
  "471f37","721f3b","98283e","bf3041","df4546","ff7660","ffb88c",
})
local cream = ramp("cream",{
  "834350","ad6453","d18a63","eba970","ffce8e","ffe6aa","fff7d3",
})
local pine = ramp("pine",{"203148","224556","30606a","39817c","66a58a","a6cdc8"})
palette[#palette+1] = {"amberVeil","#ff91282d"}
palette[#palette+1] = {"apricotVeil","#ffad4344"}
palette[#palette+1] = {"glaze","#ffdf6a57"}
palette[#palette+1] = {"radiance","#fe793015"}
palette[#palette+1] = {"bloom","#ff8a2c25"}
palette[#palette+1] = {"overhang","#23183b4f"}
palette[#palette+1] = {"soffit","#21133370"}
local s = px.sprite{w=352,h=224,palette=palette}
local c = s:layer("structures")
local abs, sqrt, min, max = math.abs, math.sqrt, math.min, math.max
local function round(n) return math.floor(n+.5) end
local function p(x,y,k) c:px(x,y,k) end
local function box(x,y,w,h,k) c:fill(x,y,w,h,k) end
local function h(x,r,y,k) c:line(x,y,r,y,k) end
local function v(x,y,b,k) c:line(x,y,x,b,k) end
local function poly(k,...)
  local points,xy = {},{...}
  for i=1,#xy,2 do points[#points+1] = {xy[i],xy[i+1]} end
  c:poly(points,k)
end
local function rows(x,y,w,colors)
  for i,k in ipairs(colors) do box(x,y+i-1,w,1,k) end
end
local function stud(x,y,lit)
  box(x,y,2,2,oak[2])
  p(x,y,lit and gold[7] or gold[5])
  p(x+1,y,lit and gold[4] or gold[3])
end
local function band(x,y,w)
  rows(x,y,w,{oak[1],gold[5],oak[6],oak[6],oak[5],oak[3],oak[1]})
  v(x,y+1,y+5,oak[3])
  v(x+1,y+1,y+4,gold[6])
  h(x+1,x+3,y+1,gold[7])
  box(x+w-4,y+2,3,3,oak[4])
  v(x+w-1,y+1,y+5,oak[2])
  stud(x+w//2-1,y+2,true)
end

-- Jettied timber frames. The boards in the shade of the gables stay
-- cool, with just a few torn fibres picking up the morning light.
local function siding(x,y,r,b,step)
  for i=x,r do
    local boardNo = (i-x)//step
    local tone = ({4,3,4,5,4,4,5,3})[boardNo%8+1]
    local phase = (i-x)%step
    if phase==0 then tone=2 elseif phase==1 then tone=tone+1 end
    v(i,y,b,board[tone])
    if phase==4 then
      for j=y+boardNo*13%21,b,31 do
        v(i,j,min(j+6+boardNo%7,b),board[tone-1])
        v(i-1,j,min(j+3,b),board[tone+1])
      end
    end
  end
end
local function beam(x,y,r,shade)
  local q = shade and 1 or 0
  rows(x,y,r-x+1,{oak[1],oak[8-q],oak[6-q],oak[6-q],oak[6-q],oak[5-q],oak[3],oak[1]})
  for u=x+6,r-12,23 do
    h(u,u+5,y+4,oak[5-q])
    h(u+2,u+8,y+2,oak[7-q])
    h(u+4,u+8,y+1,oak[9-q])
    h(u+12,u+13,y+4,oak[7-q])
  end
  stud(x+4,y+3,not shade)
  stud(r-5,y+3,false)
end
local function post(x,y,b,shade)
  local q = shade and 1 or 0
  for j,t in ipairs({1,8,7,6,6,5,4,3,1}) do
    v(x+j-5,y,b,oak[max(1,t-q)])
  end
  for j=y+3,b-12,30 do
    v(x-1,j,j+7,oak[5-q])
    v(x-2,j+6,j+10,oak[7-q])
    v(x-3,j+1,j+4,oak[9-q])
    v(x+1,j+4,j+8,oak[6-q])
  end
  if b==223 then
    band(x-5,207,11)
    box(x-6,214,13,10,slate[1])
    box(x-5,215,11,8,slate[3])
    h(x-5,x+4,215,slate[5])
    v(x-5,216,222,slate[4])
    h(x-4,x,216,slate[4])
  end
end
local function brace(x,y,d,n)
  for t=0,n do
    local u,b = x+t*d,y-t
    v(u,b-3,b+5,oak[1])
    v(u,b-2,b+2,oak[d==1 and 6 or 5])
    p(u,b-2,oak[d==1 and 8 or 7])
    p(u,b+3,oak[3])
  end
end
local function masonry(x,y,r,b)
  box(x,y,r-x+1,b-y+1,slate[2])
  for j=y,b,8 do
    for i=x-((j-y)//8)%2*8,r,17 do
      local a,z=max(i,x),min(i+15,r)
      local t=3+((i*3+j)%7<4 and 1 or 0)
      if z>a then
        box(a,j,z-a+1,min(7,b-j+1),slate[t])
        if j+6<=b then
          h(a,z,j,slate[t+1])
          h(a,min(a+3,z),j,slate[t+2])
          h(a+1,z,j+6,slate[3])
          p(a,j+6,slate[2])
          p(z,j,slate[2])
          p(z,j+1,slate[3])
          if z-a>8 then h(a+3,a+7,j+1,slate[t+1]) end
        end
      end
    end
  end
end

-- The eave drops more steeply by the ridge, then kicks out over
-- the corner posts. A cap of fresh snow slumps over its lower lip.
local function rise(t,r,height)
  return round(height*t/r + t*(r-t)/(r*5))
end
local function gable(x,y,r,height)
  for i=-r+8,r-8 do
    local a = y+rise(abs(i),r,height)
    local t = 3 + ((i+r)//6%3==0 and 1 or 0)
    if (i+r)%6==0 then t=2 end
    v(x+i,a,y+height+8,board[t])
    v(x+i,a,min(y+height+8,a+20),board[max(t-1,1)])
  end
end
local function icicle(x,y,n)
  v(x+1,y+2,y+n,slate[3])
  v(x,y,y+n,snow[3])
  v(x-1,y,y+3,snow[4])
  v(x,y,y+n-2,snow[5])
  p(x,y+n,snow[6])
  p(x-1,y+2,snow[6])
end
local function roof(x,y,r,height)
  for i=-r,r do
    local t,u = abs(i),x+i
    local a=y+rise(t,r,height)
    local sun=i<=0
    local drift=round(math.sin(i*.22)+.55*math.sin(i*.63))
    local heavy=t>r-7 or (t>22 and t<28) or (sun and t>40 and t<52)
    local top=a-(heavy and 5 or 4)+round(math.sin(i*.38))
    local lip=a+drift+(heavy and 3 or 0)
    v(u,a-1,a+12,slate[1])
    v(u,a+4,a+9,oak[sun and 6 or 5])
    p(u,a+4,oak[sun and 8 or 7])
    p(u,a+10,oak[3])
    if t%12<5 then p(u,a+7,oak[sun and 7 or 6]) end
    if t%17==0 then p(u,a+8,oak[3]) end
    v(u,a-1,a+2,slate[t%8==4 and 3 or 4])
    p(u,top-1,snow[2])
    v(u,top,lip,snow[sun and 6 or 5])
    if not sun and t%16<11 then p(u,top,snow[6]) end
    p(u,lip,snow[sun and 4 or 3])
    p(u,lip+1,snow[sun and 2 or 1])
  end
  for _,dir in ipairs({-1,1}) do
    v(x+dir*r,y+height+2,y+height+12,slate[1])
    for _,q in ipairs({{r-4,9},{r-8,14},{r-11,6},{24,7},{27,5}}) do
      icicle(x+dir*q[1],y+rise(q[1],r,height),q[2])
    end
  end
  band(x-5,y+5,11)
  c:circle(x,y+1,6,oak[1],true)
  c:circle(x,y+1,5,gold[5],true)
  c:circle(x,y+1,4,oak[3],true)
  c:circle(x,y+1,3,gold[4],true)
  c:circle(x-1,y,2,gold[6],true)
  h(x-2,x,y-1,gold[7])
  p(x-2,y,gold[8])
  h(x-5,x+3,y-4,snow[5])
  h(x-4,x+2,y-5,snow[6])
  h(x-2,x+1,y-6,snow[6])
end

-- Brickwork narrows to a clear steam vent over the oven at (116,21).
local function chimney()
  box(105,22,23,60,oak[1])
  for y=28,76,6 do
    box(106,y,21,5,board[5])
    box(106,y,3,5,oak[7])
    box(120,y,7,5,board[3])
    h(106,119,y,oak[8])
    h(108,115,y+1,board[7])
    v(y%12==4 and 113 or 118,y,y+4,board[2])
    p(107,y+1,oak[9])
  end
  for _,y in ipairs({21,43}) do
    band(103,y,27)
    h(104,113,y+1,gold[7])
    h(106,108,y+1,gold[8])
    stud(107,y+3,true)
    stud(123,y+3,true)
  end
  box(103,20,8,2,snow[4])
  h(104,111,20,snow[6])
  h(105,109,19,snow[6])
  h(124,129,20,snow[5])
end

-- Shaped openings have a curved lintel and a vertical jamb. The warm
-- light grows from sill to springing line, receding under the arch.
local function opening(x,r,y,a,b,k)
  for u=-r,r do
    local top = y-round(a*sqrt(1-(u/r)^2))
    v(x+u,top,b,k)
  end
end
local function arch(x,r,y,a,b)
  opening(x,r+5,y,a+5,b+2,oak[1])
  opening(x,r+4,y,a+4,b+1,oak[7])
  opening(x+1,r+3,y+1,a+4,b+1,oak[4])
  opening(x,r+3,y+1,a+3,b,oak[6])
  opening(x,r+1,y+1,a+2,b,oak[2])
  for _,dir in ipairs({-1,1}) do
    stud(x+(r+3)*dir-1,y,dir==-1)
    c:line(x+dir*(r-1),y-a//2,x+dir*(r+2),y-a//2-2,oak[3])
    v(x+dir*(r+3),y+5,b-3,oak[dir==-1 and 7 or 5])
  end
  band(x-3,y-a-6,7)
end
local function glass(x,r,y,a,b,warm)
  for u=-r,r do
    local top = y-round(a*sqrt(1-(u/r)^2))
    for j=top,b do
      local light = warm-2.5*(u/r)^2-3*((j-y-6)/(a+6))^2
      if j-top<2 then light=light-2 end
      if (u+j)%21<4 then light=light+.9 end
      p(x+u,j,glow[min(10,max(1,round(light)))])
    end
  end
end
local function mullion(x,y,b)
  v(x-1,y,b,oak[3])
  v(x,y,b,oak[4])
  v(x+1,y+1,b,gold[4])
end
local function window(x,y,r,b,light)
  arch(x,r,y,r,b)
  glass(x,r,y,r,b,light)
  for _,dir in ipairs({-1,1}) do
    c:line(x,y+1,x+dir*(r-3),y-r+4,gold[3])
    c:line(x,y,x+dir*(r-3),y-r+3,oak[3])
    c:line(x+dir*3,y+8,x+dir*7,y+4,glow[8])
  end
  mullion(x,y-r,b)
  rows(x-r,y,r*2+1,{oak[3],gold[3]})
  rows(x-r,y+10,r*2+1,{oak[3],gold[3]})
  rows(x-r-6,b+1,2*r+13,{oak[1],oak[7],oak[5],oak[3],oak[1]})
end

-- Frost packs into the corners and the tips of the fir branches.
local function drift(x,y,n)
  for i=0,n do
    local a = min(i,n-i)
    local deep = round(min(1,a/4)*(2.2+math.sin(i*.45)+math.sin(i*.18)))
    v(x+i,y-deep,y+1,snow[4])
    v(x+i,y-deep,y,snow[i<n*.7 and 6 or 5])
    p(x+i,y+1,snow[2])
    if a<2 then p(x+i,y,snow[4]) end
  end
end
local function sprig(x,y,d)
  for i=0,8 do
    local u,b=x+d*i,y+i//3
    v(u,b-2,b+2,pine[1])
    v(u,b-1,b+1,pine[2])
    c:line(u,b,u-d*2,b-2,pine[i%3==0 and 5 or 3])
    c:line(u,b+2,u-d*2,b+4,pine[i%2==0 and 3 or 2])
  end
  h(x,x+2,y,pine[4])
  box(x-1,y,3,3,berry[3])
  p(x-1,y,berry[6])
  p(x,y+1,berry[5])
  p(x+2,y+2,berry[5])
  p(x+2,y+1,berry[7])
end
local function planter(x,y)
  rows(x-17,y,35,{oak[1],oak[7],oak[5],oak[4],oak[4],oak[3],oak[2],oak[1]})
  for u=x-14,x+12,9 do stud(u,y+4,true) end
  for u=x-12,x+12,8 do
    sprig(u,y-1,(u<x and -1 or 1))
  end
  local start=({[114]=-16,[215]=-3,[58]=-7})[x]
  drift(x+start,y-3,11)
  h(x-start//2,x-start//2+2,y-2,snow[4])
  p(x-10,y+1,berry[6])
  p(x+7,y,berry[6])
end

-- Three ivory steam curls and the pastry carved in a berrywood medallion.
local function emblem(x,y)
  for j=-24,24 do
    for i=-30,30 do
      local d=sqrt((i/30)^2+(j/24)^2)
      if d<=1 then
        local sun=i+j<0
        local k=berry[2]
        if d>.96 then k=oak[1]
        elseif d>.92 then k=gold[sun and 7 or 3]
        elseif d>.85 then k=oak[sun and 6 or 4]
        elseif d>.8 then k=oak[2]
        elseif d>.75 then k=gold[sun and 5 or 4]
        elseif d>.68 then k=berry[1]
        elseif j<-1 then k=berry[3] end
        p(x+i,y+j,k)
      end
    end
  end
  for _,d in ipairs({-1,1}) do
    for _,q in ipairs({{27,0},{21,13},{19,-15}}) do
      stud(x+q[1]*d-1,y+q[2]-1,d<0)
    end
    for i=1,3 do
      local u=x+d*(27+i*3)
      local b=y+1-i*3
      poly(oak[2],u-d*3,b+8,u-d*3,b+2,u+d*4,b-4,u+d*3,b+3)
      c:line(u-d*2,b+5,u+d*3,b-2,gold[4])
      c:line(u,b+1,u+d*3,b-2,gold[7])
    end
  end
  c:grid(x-9,y-14,{
    "........w.........",
    "..a....wa......a..",
    ".wa....w......wa..",
    ".w.a...aw.a...w.a.",
    ".aw.....we....aw..",
    "..we.....we....we.",
    "...e....wa......e.",
    "..a....a.......a..",
  },{w=cream[7],a=cream[5],e=gold[5]})
  c:grid(x-17,y-5,{
    "............ooooooooooo............",
    "........ooooLLLLLLLLLLgoooo........",
    ".....oooLLWWWWLLLLLLLggggggooo.....",
    "...ooLLWWWLLgaLLLgaggggaggggggoo...",
    "..oLLWWLLLgaaLLLLaaagggaaagggbbbo..",
    ".oLLWLLLLgaaLLLLgaaggggggaagbbbbbo.",
    "oLLWLLLgggaLLLLggaggggggggagbbbbboo",
    "oLLgggggggggggggggggggggggbbbbaaaao",
    "RoRaaRaaRaaRaaRaaRaaRaaRaaRaaRaaRoR",
    "oWWLLgWLLgWLLgWLLgWLLgLLLgLLggLgggo",
    "oLLgggbggbbggbbggbbggbbggbaggbbggao",
    ".oaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaao.",
    "..oLLWLLggggggggggggggggbbbbbbbao..",
    "..oLLgggbggbggbggbggbggbggbggbao...",
    "...oLgggbggbggbggbggbggbggbbbbao...",
    "....ogggbggbggbggbggbggbggbbbao....",
    "....oabbbbbbbbbbbbbbbbbbbbaaaao....",
    ".....oaaoooooooooooooooooooaao.....",
    "......ooooooooooooooooooooooo......",
  },{o=oak[2],R=berry[5],a=gold[2],b=gold[4],g=gold[6],L=gold[7],W=gold[8]})
end

local function townhouse()
  siding(92,99,237,223,7)
  gable(165,12,85,79)
  -- A king post and the braces underneath the shop crest.
  post(165,22,130,true)
  brace(141,53,1,25)
  brace(189,53,-1,25)
  beam(129,49,201,true)
  brace(96,101,1,43)
  brace(234,101,-1,43)
  beam(90,86,239,true)
  for _,u in ipairs({92,137,193,237}) do
    post(u,86,155,u==193)
    band(u-5,86,11)
  end
  brace(145,129,1,40)
  brace(185,129,-1,40)
  band(160,105,11)
  beam(90,130,239,true)
  window(114,99,12,117,6)
  window(215,99,12,117,7)
  planter(114,120)
  planter(215,120)
  roof(165,12,85,79)
  emblem(165,70)
end

-- Small pies in dark crimped tins. The slits in the crust repeat
-- the carved sign.
local function pie(x,y)
  c:grid(x-8,y-7,{
    ".....ooooooo.....",
    "...ooWLLLLggoo...",
    "..oWLLaLLaLgggo..",
    ".oLLgagggagggbbo.",
    "oWLgLLgLLgLLgLggo",
    "oabbbabbaabbbaabo",
    ".oLggggggbbbbbao.",
    "..obbbbbbbbaaao..",
  },{o=oak[2],a=gold[2],b=gold[4],g=gold[6],L=gold[7],W=gold[8]})
end

-- Frosted west loft above the firewood rack.
local function west()
  siding(16,123,97,223,7)
  gable(58,64,55,52)
  masonry(16,163,91,223)
  post(58,72,151,true)
  brace(21,149,1,29)
  brace(84,143,-1,21)
  beam(14,120,98)
  post(17,118,223)
  band(12,119,11)
  beam(13,162,94,true)
  for _,u in ipairs({35,76}) do post(u,130,161,true) end
  brace(41,157,1,27)
  brace(69,157,-1,27)
  -- A small round window, the fan of the local ferry in the tracery.
  for i,t in ipairs({oak[1],oak[7],oak[5],oak[6],oak[3],oak[1],glow[2]}) do
    c:circle(58,109,19-i,t,true)
  end
  glass(58,11,109,11,110,7)
  for j=0,10 do
    local w=round(sqrt(121-j*j))
    h(58-w,58+w,110+j,glow[j<7 and 6 or 5])
  end
  for _,d in ipairs({-1,1}) do
    c:line(58,113,58+d*9,103,oak[3])
    c:line(58,114,58+d*9,104,gold[3])
    c:line(58+d*7,118,58+d*7,101,oak[3])
  end
  mullion(58,98,120)
  rows(46,111,25,{oak[3],gold[4]})
  planter(58,124)
  roof(58,64,55,52)
  -- Bell-shaped arch over neatly stacked split logs.
  arch(56,24,202,18,222)
  opening(56,24,202,18,223,oak[1])
  for _,log in ipairs({
    {39,217,5},{48,218,4},{56,217,4},{66,217,5},{75,218,4},
    {36,209,3},{43,209,4},{52,210,4},{61,208,5},{71,209,4},{77,211,3},
    {40,203,3},{48,202,5},{56,201,3},{66,200,4},{74,203,4},
    {55,195,3},{61,194,3},{70,195,3},
  }) do
    local x,y,r=table.unpack(log)
    local tone=(x+y)%3
    c:circle(x,y,r,oak[2],true)
    c:circle(x,y,r-1,oak[tone+4],true)
    h(x-1,x+1,y-r+1,oak[tone+6])
    h(x-2,x-1,y-r+2,oak[tone+6])
    h(x-1,x+1,y+r-2,oak[tone+3])
    c:circle(x,y,r-3,oak[tone+3],false)
    c:line(x+1,y+1,x+r//2,y+r//2,oak[3])
  end
  rows(29,220,54,{oak[5],oak[3],oak[2],oak[1]})
  drift(26,220,14)
end

-- The shutters pin back outside a bright second workroom. The gap
-- right of the sill receives the separate basket at local (320,96).
local function hatch()
  arch(277,20,60,15,73)
  opening(277,20,60,15,73,glow[1])
  opening(277,19,60,14,73,glow[3])
  glass(277,17,60,13,72,9.5)
  for _,u in ipairs({268,277,286}) do
    v(u,48+abs(277-u)//4,71,glow[3])
    v(u+1,49+abs(277-u)//4,71,glow[5])
    c:line(u,54,u+4,58,glow[4])
    c:line(u,54,u-4,58,glow[4])
  end
  rows(260,58,35,{glow[3],glow[5]})
  rows(260,65,35,{glow[3],glow[5]})
  -- Pots left of the open sash.
  for _,u in ipairs({261,268}) do
    local y = u==261 and 61 or 56
    v(u,50+abs(268-u)//2,y,oak[3])
    c:circle(u,y,3,oak[3],true)
    c:circle(u,y,2,oak[6],true)
    h(u-1,u,y-2,gold[6])
    p(u-1,y-1,gold[7])
    h(u-1,u+1,y+1,oak[4])
  end
  for _,dir in ipairs({-1,1}) do
    local u = 277+dir*25
    local edge = u+dir*10
    local l,r=min(u,edge),max(u,edge)
    poly(oak[1],u,57,edge,61,edge,76,u,76)
    for t=1,9 do
      local x=u+t*dir
      local y=59+t//3
      v(x,y,75,berry[t%4==0 and 2 or 3])
      v(x,y,y+4,berry[2])
      v(x,y+5,73,berry[t<5 and 5 or 4])
      if t%4==0 then v(x,y+5,74,berry[2]) end
    end
    for _,y in ipairs({62,71}) do
      rows(l,y,r-l+1,{oak[3],oak[6],oak[4],oak[2]})
      stud(u+dir*5-1,y+1,true)
    end
    v(u,57,74,gold[5])
    v(u-dir,56,73,gold[6])
  end
  rows(251,73,53,{oak[2],gold[7],gold[5],oak[5],oak[3],oak[1]})
  h(260,297,74,glow[9])
  h(282,298,75,glow[7])
  -- The baker's board and a folded cloth on the far end of the sill.
  box(256,72,24,2,oak[3])
  h(257,279,72,gold[5])
  pie(268,71)
  box(286,72,10,7,berry[3])
  box(287,72,8,6,cream[5])
  v(288,72,77,cream[7])
  v(292,73,77,cream[3])
  h(287,294,76,berry[5])
  h(286,295,72,cream[7])
end

local function east()
  siding(225,88,328,223,7)
  gable(277,23,62,59)
  post(277,33,86,true)
  post(323,86,223)
  post(253,78,129,true)
  brace(317,93,-1,24)
  beam(239,82,329)
  band(318,82,11)
  roof(277,23,62,59)
  hatch()
  -- The light falls to the right of the counter onto the timbers,
  -- with a dimmer edge to show where it meets the lip of the deck.
  local light=s:layer("spill")
  light:poly({{259,76},{296,76},{332,95},{266,95}},"amberVeil")
  light:poly({{264,75},{294,75},{326,95},{275,95}},"apricotVeil")
  light:poly({{270,75},{293,75},{314,91},{282,86}},"glaze")
  -- The upper and lower storeys meet in a deep timber sill.
  beam(235,120,328,true)
  brace(245,156,1,29)
  brace(321,156,-1,29)
  post(283,126,166,true)
  beam(238,155,328)
  band(278,155,11)
  band(318,155,11)
  h(253,268,156,oak[8])
  sprig(277,156,-1)
  sprig(287,157,1)
  sprig(283,155,-1)
  drift(272,152,14)
  masonry(238,163,317,223)
  -- Paired plank doors to the cellar.
  arch(282,23,189,16,222)
  for i=-23,23 do
    local top=189-round(16*sqrt(1-(i/23)^2))
    local t=(i+23)%6
    local tone=({2,5,4,4,4,4})[t+1]
    v(282+i,top,222,board[tone])
    v(282+i,top,top+3,board[max(2,tone-1)])
  end
  for _,d in ipairs({-1,1}) do
    for _,y in ipairs({191,211}) do
      local l=d<0 and 258 or 292
      rows(l,y,15,{slate[2],slate[5],slate[4],slate[3],slate[1]})
      stud(l+2,y+1,true)
      stud(l+11,y+1,false)
    end
    local u=282+d*6
    c:circle(u,201,3,oak[1],false)
    c:circle(u,200,3,gold[4],false)
    h(u-2,u,198,gold[6])
    stud(u-1,196,true)
  end
  v(282,173,222,oak[1])
  h(254,310,222,slate[2])
  drift(301,221,22)
end

-- Copper-clad bread oven. A crown of firebricks and a warm brass lip
-- frame the light inside the low vault.
local function oven()
  box(88,168,53,56,oak[2])
  for j=0,6 do
    local y = 172+j*5
    for i=0,4 do
      local x = 89+i*10+(j%2)*4
      local t = 4+((i*3+j)%5<2 and 1 or 0)
      box(x,y,9,4,oak[t])
      h(x,x+8,y,oak[t+1])
      h(x+1,x+3,y,oak[t+2])
    end
  end
  arch(114,17,192,11,201)
  for a=-4,4 do
    local angle=a*math.pi/9
    local x=114+round(21*math.sin(angle))
    local y=192-round(15*math.cos(angle))
    c:line(x,y,x-round(3*math.sin(angle)),y+round(3*math.cos(angle)),oak[3])
    p(x+1,y+1,oak[7])
  end
  band(110,174,9)
  opening(114,17,192,11,201,oak[1])
  for i=-16,16 do
    local top=192-round(10*sqrt(1-(i/16)^2))
    for j=top,200 do
      local heat=5.1-(i/9)^2-((j-198)/7)^2
      if (j-2)%4==0 or (i+j//4*5)%9==0 then heat=heat-.6 end
      p(114+i,j,glow[max(1,round(heat))])
    end
  end
  poly(glow[5],98,200,101,195,102,191,106,196,108,193,109,187,111,190,
       114,189,117,185,116,191,119,194,122,189,124,193,124,196,128,193,130,200)
  poly(glow[7],100,200,103,194,105,196,108,196,110,190,112,192,114,195,
       117,191,118,195,120,196,122,193,123,197,126,196,128,200)
  poly(glow[9],103,200,105,197,106,199,109,196,110,193,113,196,114,197,
       117,194,119,198,122,196,123,200)
  h(109,120,199,glow[10])
  h(106,122,200,glow[9])
  p(106,189,glow[7])
  p(115,185,glow[8])
  p(121,188,glow[7])
  rows(90,201,48,{oak[3],gold[5],oak[7],oak[5],oak[3],oak[2]})
  h(98,130,201,glow[6])
  h(103,125,201,glow[8])
  h(110,120,201,glow[10])
  h(97,130,202,glow[6])
  h(107,121,203,gold[6])
  -- Hinged grate and draught slots.
  box(93,207,42,16,slate[1])
  box(94,208,40,13,slate[3])
  h(95,133,208,slate[5])
  for x=100,129,4 do
    box(x,211,2,7,slate[1])
    v(x,215,217,glow[2])
    p(x,217,glow[(x%3)+3])
  end
  for _,x in ipairs({94,132}) do
    stud(x,210,true)
    stud(x,217,false)
  end
end

-- The street door clears a 48 px Traveller by six pixels. Divided
-- amber glass above, a berry-red panel and a heavy latch below.
local function entrance()
  box(143,169,35,55,oak[1])
  box(145,170,31,54,berry[2])
  box(146,171,29,51,berry[4])
  box(147,171,26,50,berry[3])
  box(148,173,25,30,oak[2])
  glass(160,11,184,9,200,8)
  for _,x in ipairs({156,164}) do
    mullion(x,176,200)
    c:line(x,180,x+4,184,oak[4])
    c:line(x,180,x-4,184,oak[4])
  end
  for _,y in ipairs({184,193}) do
    rows(149,y,23,{oak[3],gold[3]})
  end
  v(147,178,219,berry[5])
  v(174,184,220,berry[2])
  h(149,171,201,gold[5])
  h(148,172,203,berry[6])
  box(149,206,23,13,berry[1])
  box(150,207,21,11,berry[4])
  box(151,208,19,9,berry[3])
  h(151,170,207,berry[5])
  h(151,170,218,berry[5])
  c:circle(160,212,4,berry[2],true)
  poly(gold[5],160,208,164,212,160,216,156,212)
  poly(gold[3],160,210,162,212,160,214,158,212)
  p(159,210,gold[7])
  box(170,198,5,11,oak[3])
  c:circle(172,202,3,oak[2],true)
  c:circle(172,201,2,gold[4],true)
  h(171,173,200,gold[6])
  p(171,200,gold[8])
  h(145,175,221,berry[5])
  h(144,176,222,oak[2])
  h(145,175,223,oak[6])
  h(149,161,223,gold[5])
end

local function shopfront()
  box(181,170,59,54,oak[1])
  box(182,173,57,38,oak[4])
  glass(210,27,187,14,207,7.8)
  -- A distant window reflects in the counter glass.
  for _,x in ipairs({192,210,228}) do
    v(x,177,200,glow[3])
    v(x+1,177,200,glow[5])
    c:line(x,179,x+6,185,glow[4])
    c:line(x,179,x-6,185,glow[4])
  end
  rows(183,185,55,{glow[3],glow[5]})
  for _,d in ipairs({-1,1}) do
    for i=0,16 do
      local x=210+(27-i)*d
      local h=round((17-i)^2/20)
      v(x,171,174+h,berry[1])
      v(x,172,173+h,berry[2+i%4//3])
      p(x,173+h,gold[5])
    end
  end
  -- Two shelves of golden pies. A gap on the high shelf keeps the
  -- silhouette of the dishes clear of the hot panes behind them.
  for _,y in ipairs({193,206}) do
    rows(182,y,57,{oak[2],gold[5],oak[5],oak[2]})
    h(187,218,y+1,gold[6])
  end
  for _,x in ipairs({200,220}) do
    pie(x,192)
  end
  for _,x in ipairs({192,210,228}) do
    pie(x,205)
  end
  for _,x in ipairs({184,237}) do
    v(x,180,205,oak[3])
    v(x-1,183,204,oak[7])
  end
  rows(182,210,57,{oak[7],oak[5],oak[3],oak[2]})
  for x=184,228,11 do
    box(x,214,10,9,oak[4])
    h(x,x+9,214,oak[5])
    v(x,214,222,oak[6])
    stud(x+4,217,true)
  end
  h(182,237,222,oak[3])
  h(182,237,223,oak[1])
end

-- Alternating bolts of cloth bulge over the awning frame and turn
-- into sewn scallops. The narrow braid follows each hanging curve.
local function awning()
  local l = 77
  for i=0,12 do
    local shades = i%2==0 and berry or cream
    for j=-6,6 do
      local x = l+i*13+j+6
      local inset = max(0,abs(x-161)-73)
      local y = 149+inset
      local deep = abs(j)
      local edge = 168-round(4*(deep/6)^2)
      local t = j==-6 and 2 or (j>3 and 3 or 4)
      v(x,y,edge+1,oak[1])
      v(x,y+1,161,shades[t+1])
      if j>-6 and j<1 then
        v(x,max(y+1,156),159,shades[t+2])
      end
      p(x,160,shades[t])
      p(x,161,shades[max(1,t-1)])
      v(x,162,edge-2,shades[t])
      p(x,edge-2,shades[t+1])
      p(x,edge-1,gold[j<0 and 6 or 5])
      p(x,edge,shades[t-1])
    end
  end
  drift(85,151,35)
  drift(132,151,60)
  drift(205,151,33)
  drift(79,158,20)
  drift(108,157,17)
  drift(173,157,16)
  drift(222,158,20)
  for _,x in ipairs({83,88,236,240}) do icicle(x,157,x%3+4) end
end

-- Tiny brass lanterns on the uprights, just below the scallops.
local function lantern(x,y)
  c:grid(x-5,y-10,{
    "....bbb....",
    "....bgb....",
    "...obgbo...",
    "...bWWgb...",
    "..bWgggbo..",
    ".bWLgagabo.",
    "bWLLgggaabo",
    "obbLgggbbbo",
    ".bgLggggab.",
    ".bLYWYWYgb.",
    ".bLYWYWYgb.",
    ".bLYWYWYgb.",
    ".bgYWYWYgb.",
    "..gLYLYgb..",
    "..baagabb..",
    ".bgLLgggab.",
    "..bbgabbo..",
    "....bgb....",
    "....oao....",
  },{o=oak[2],b=gold[2],a=gold[4],g=gold[6],L=gold[7],Y=glow[9],W=glow[10]})
end
local function street()
  oven()
  entrance()
  shopfront()
  for _,x in ipairs({85,140,180,242}) do
    post(x,155,223,x==180)
    band(x-5,171,11)
  end
  awning()
  lantern(85,185)
  lantern(242,185)
  -- Frost at the foot of the windward posts.
  drift(10,221,14)
  drift(73,222,10)
  drift(233,221,21)
  h(141,145,222,snow[4])
  p(142,221,snow[6])
end

local function lighting()
  local shade=s:layer("shadow")
  -- The projecting balconies cast broad shadows over the siding.
  for _,q in ipairs({{14,160,79},{96,128,223},{256,96,327}}) do
    local x,y,r=table.unpack(q)
    shade:fill(x,y+3,r-x+1,13,"overhang")
    shade:fill(x,y+7,r-x+1,5,"soffit")
    for i=x+3,r-13,19 do
      shade:line(i,y+10,i+10,y+20,"overhang")
      shade:line(i+1,y+10,i+11,y+20,"overhang")
    end
  end
  for i=0,12 do
    for u=-6,6 do
      local x = 83+i*13+u
      local y = 170-round(4*(u/6)^2)
      shade:line(x,y,x,y+4,"overhang")
      shade:line(x,y,x,y+1,"soffit")
    end
  end
  for _,q in ipairs({{15,170,77},{250,163,318},{257,128,318}}) do
    local x,y,r=table.unpack(q)
    shade:fill(x,y,r-x+1,5,"overhang")
    shade:fill(x,y,r-x+1,2,"soffit")
  end
  local radiance=s:layer("warmth")
  for _,q in ipairs({
    {85,186,14,16},{242,186,15,16},{114,197,27,19},{210,192,34,25},
    {160,188,19,23},{277,61,26,23},{114,104,17,17},{215,104,18,17},
  }) do
    local x,y,r,a=table.unpack(q)
    radiance:ellipse(x,y,r,a,"radiance",true)
  end
  for _,x in ipairs({85,242}) do
    radiance:ellipse(x,186,9,10,"bloom",true)
  end
  radiance:ellipse(114,197,19,12,"bloom",true)
end
chimney()
west()
east()
townhouse()
street()
lighting()
return s

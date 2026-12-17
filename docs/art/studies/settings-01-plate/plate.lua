-- Settings 01. Daylight on the floating reed beds, side elevation.
local s = px.sprite{w=246,h=122,palette=require("palette")}
s:tag("Static",1,1)
s:duration(1,1000)
local c = s:layer("Lake")
local ink,shadow,stone,face = "outline","pants_d","pants","pants_l"
local deep,water,foam = "rune_d","rune","rune_l"
local root,amber,gold,sun = "brass_d","brass","brass_l","linen_l"
local plum,purple,lilac = "coat_d","coat","coat_l"
local seed = 197
local function r(n)
  seed = seed * 48271 % 2147483647
  return seed % n
end
local function line(k,...)
  c:path({...},k,false)
end
local function rock(k,...)
  c:poly({...},k)
end
local function glint(x,y,k)
  c:fill(x-2,y,5,1,k)
  c:fill(x,y-3,1,7,k)
end

-- Broken planes of reflected sky. The larger, darker pools fall behind
-- the travellers. The left edge catches light from a third, offscreen spring.
c:fill(0,0,246,122,water)
for i=1,110 do
  local x,y=r(278)-16,r(116)
  local k = r(4)<2 and water or "iron"
  if y<40 or x<22 or y>88 then k=r(4)==0 and "iron_l" or water end
  c:ellipse(x,y,12+r(31),1+r(4),k,true)
end
for _,a in ipairs({57,46,39,22}) do
  c:ellipse(-4,39,a,3+a//5,lilac,false)
  c:ellipse(-4,38,a,3+a//5,"iron_l",false)
end
for i=1,435 do
  local x,y=r(256)-8,r(113)
  local bright = x<22 or y<34 or r(3)==0
  local k=bright and "iron_l" or (r(2)==0 and "iron" or water)
  if x<35 and y>18 and y<61 and r(2)==0 then k=lilac end
  c:fill(x,y,2+r(8),1,k)
  if bright and r(3)==0 then
    c:fill(x+r(4),y,1+r(6),1,foam)
    c:px(x-2,y,foam)
  end
end
for _,p in ipairs({{5,40},{24,13},{36,36},{12,54},{165,57},{57,71},{175,33},{231,74}}) do
  glint(p[1],p[2],foam)
end

-- Arching sedge blades carry short, sunlit panicles.
local function reed(x,y,w,h)
  local d=w<0 and -1 or 1
  for i=0,64 do
    local t=i/64
    local u,v=x+w*t*t,y-h*(2.8*t-1.8*t*t)
    c:px(u+d,v+1,root)
    c:px(u,v,t<0.44 and amber or gold)
    if i>=35 and i<62 then
      c:px(u,v-1,gold)
      c:px(u+d,v-1-r(2),r(3)==0 and gold or sun)
      if r(3)==0 then c:px(u,v+1,amber) end
    end
  end
end
local function fan(x,y,h)
  for _,p in ipairs({{-33,39},{-17,43},{22,32},{-26,26},{9,36},{-12,21},{30,21}}) do
    reed(x+r(7)-3,y,p[1]*h/45,p[2]*h/45)
  end
end
local function flowers(x,y,h)
  for j=0,2 do
    local u,v=x+j*7,y-h+r(10)
    line(deep,{u+1,y},{u,v})
    for i=0,7+r(6) do
      local a=u+(-1)^i*r(3)
      c:fill(a-1,v+i,2,2,purple)
      c:fill(a-1,v+i,2,1,lilac)
      if i%3==0 then c:px(a-1,v+i,"skin_l") end
    end
  end
end
local function turf(x,y)
  c:fill(x,y,1,3,root)
  local h=r(4)
  local a=x+r(5)-2
  line(r(3)==0 and deep or amber,{x,y},{a,y-h})
  c:px(a,y-h,gold)
  c:fill(x,y,1+r(3),1,r(2)==0 and sun or gold)
  if r(3)==0 then c:px(x,y+1,amber) end
end
local function moss(x,y,h)
  for j=0,h do
    if r(8)==0 then x=x+r(3)-1 end
    c:px(x,y+j,shadow)
    if j<h*0.68 or r(3)==0 then
      c:px(x-1,y+j,r(3)==0 and root or deep)
      c:px(x+1,y+j,ink)
      if r(5)==0 then c:px(x-2,y+j+1,amber) end
    end
  end
end

local function shelf(x,y)
  local function slab(k,...)
    local pts={...}
    for _,p in ipairs(pts) do p[1],p[2]=x+p[1],y+p[2] end
    c:poly(pts,k)
  end
  slab(ink,{-54,1},{43,0},{38,8},{28,9},{20,16},{14,15},{2,27},
       {-11,25},{-16,19},{-26,15},{-32,8},{-49,7})
  slab(stone,{-34,5},{34,4},{21,13},{7,15},{0,24},{-13,19},{-25,13})
  slab(plum,{-19,10},{-6,13},{5,10},{20,10},{2,25},{-9,24})
  slab(face,{-28,6},{-19,7},{-18,12},{-24,11})
  slab(purple,{-12,16},{-7,17},{-2,24},{-8,22})
  slab(shadow,{4,15},{20,8},{29,9},{16,14})
  for i=1,48 do
    local a,b=x+r(50)-25,y+4+r(10)
    c:fill(a,b,1+r(4),1,r(3)==0 and face or shadow)
  end
  for _,p in ipairs({{-50,16},{-46,8},{-38,24},{-34,39},{-32,30},
      {-25,17},{-21,23},{-13,12},{15,16},{24,29},{28,19},{37,14}}) do
    moss(x+p[1],y+3,p[2])
  end
  -- Braided mana and a broken reflection below the spring.
  local function vein(k,points)
    local pts={}
    for i,p in ipairs(points) do pts[i]={x+p[1],y+p[2]} end
    c:path(pts,k,false)
  end
  local flow={{0,15},{4,23},{0,28},{4,34},{3,38},{-8,44},{-9,49},
              {-3,54},{-5,58},{-4,61}}
  for j=1,#flow-1 do
    local p,q=flow[j],flow[j+1]
    for dx=-3,3 do
      c:line(x+p[1]+dx,y+p[2],x+q[1]+dx,y+q[2],
        math.abs(dx)==3 and face or lilac)
    end
  end
  vein(purple,{{-15,12},{-10,15},{-9,18},{3,23},{14,12}})
  vein(lilac,{{-18,13},{-9,16},{-8,19},{3,24},{12,13},{19,11}})
  vein(sun,{{-10,16},{1,22},{6,20},{9,15}})
  vein(foam,flow)
  vein("skin_l",{{-1,15},{3,23},{-1,28},{3,34},{2,38},{-4,41}})
  vein(lilac,{{-5,10},{-3,17},{4,22},{9,12}})
  vein(lilac,{{-11,28},{-10,32},{-4,35},{-5,42}})
  vein("iron_l",{{7,17},{3,26},{8,34},{6,43},{0,46}})
  for i=1,16 do
    local a,b=x+r(24)-14,y+20+r(40)
    c:fill(a,b,1,2,lilac)
    c:px(a,b+2,foam)
  end
  glint(x+2,y+22,foam)
  c:ellipse(x-4,y,49,4,root,true)
  for a=-52,43 do
    local b=y+(a*a)//900
    if r(4)==0 then moss(x+a,b,3+r(7)) end
    turf(x+a,b-1)
  end
end
fan(120,25,30)
flowers(81,24,20)
shelf(114,24)
shelf(205,-10)

-- Near bank, with a split stone outcrop under the rightmost tuft.
fan(57,114,46)
fan(214,98,36)
reed(233,91,16,24)
reed(230,91,-6,19)
flowers(5,113,24)
flowers(84,114,22)
flowers(171,113,31)
rock(shadow,{180,115},{195,98},{217,91},{245,87},{245,115})
rock(stone,{186,112},{201,97},{216,94},{200,112})
rock(face,{191,107},{199,97},{211,95},{205,101},{198,103})
rock(stone,{206,112},{225,95},{245,92},{236,104},{221,112})
line("linen",{190,109},{198,99},{208,96},{204,100},{200,101},{195,108})
line(face,{213,111},{226,99},{238,96},{229,102},{227,107})
for x=182,245 do
  local y=90+math.floor(22*((245-x)/63)^3)
  turf(x,y+r(2))
  if r(3)==0 then c:fill(x,y+3+r(6),2,1,root) end
end
for x=0,245 do
  local h=3+r(8)
  if x>95 and x<166 then h=h//2 end
  line(deep,{x,115},{x+r(10)-5,115-h})
  line(r(2)==0 and amber or root,{x,115},{x+r(7)-3,116-h})
end
for _,x in ipairs({22,43,59,68,76,165,180,232,240}) do
  for i=1,7 do
    local u,v=x+r(6),112
    local a,b=u+r(22)-11,v-6-r(12)
    line(deep,{u,v},{(u+a)/2,b+3},{a,b})
    line(r(2)==0 and gold or amber,{u-1,v},{(u+a)/2-1,b+3},{a,b})
  end
end
c:fill(0,114,246,8,root)
for x=0,245 do
  turf(x,113+r(3))
  c:fill(x,116+r(2),1+r(5),1,gold)
  c:fill(x,118+r(4),1+r(4),1,r(2)==0 and amber or "linen_d")
end
return s

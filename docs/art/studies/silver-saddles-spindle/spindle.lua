-- Silver Saddles winding head, 224 x 148. Sunlit oak, brass and clear glass.
local p={table.unpack((require("palette")))}
for _,v in ipairs({
  {"shine","#ffefac"},{"white","#fffbeb"},{"warm","#d49860"},
  {"oak","#553739"},{"berry","#481657"},{"violet","#802785"},
  {"bloom","#b055b0"},{"ice","#9dd7ec"},{"rose","#f6b6f8"}
}) do p[#p+1]=v end
local s=px.sprite{w=224,h=148,palette=p}
local c=s:layer("structures")
local ink="outline"
local wood={ink,"hair_d","leather_d","oak","leather","leather_l","warm"}
local gold={ink,"leather_d","brass_d","brass","brass_l","shine","white"}
local function stud(x,y,r)
  c:circle(x,y+1,r,ink,true)
  c:circle(x,y,r,"brass_d",true)
  c:circle(x,y,r-1,"brass",true)
  c:px(x,y-r+1,"shine")
  c:px(x+r-1,y,"brass_l")
end
local function strap(x,y,w,h)
  c:fill(x-w,y,w*2+1,h,ink)
  for i=1,w*2-1 do
    local tone=i<4 and 3 or i==4 and 5 or i>w*2-4 and 5 or 4
    local u=x-w+i
    c:fill(u,y+1,1,h-3,gold[tone])
    c:px(u,y+1,gold[tone+1])
    c:px(u,y+h-2,gold[tone-1])
  end
  if w>8 then
    for _,a in ipairs({x-w+3,x+w-3}) do stud(a,y+h//2,1) end
    stud(x,y+h//2,3)
  end
end
-- Timber diagonals meet beneath the sill.
for _,x in ipairs({68,206}) do
  for i=0,31 do
    local u=x+(x==68 and i or -i)
    for k=1,13 do
      local tone=({1,6,5,4,4,3,4,4,3,2,2,2,1})[k]
      c:px(u,133-i*3//4+k,wood[tone])
    end
  end
end
for j,t in ipairs({1,6,5,4,5,5,4,3,4,4,2,1}) do
  c:line(68,108+j,206,108+j,wood[t])
  local x=75+j*17%100
  if j>1 and j<10 then c:line(x,108+j,x+10,108+j,wood[t-1]) end
end
for _,x in ipairs({68,206,137}) do
  local h=x==137 and 44 or 83
  local w=x==137 and 12 or 10
  for i=-w,w do
    for y=h,140 do
      local t=({3,5,4,4,5,5,4})[(i+x)%7+1]
      if i< -w+4 or y<h+6 then t=t-2 end
      if i==w-1 or y==h+1 then t=7 end
      if math.abs(i)==w or y==h then t=1 end
      if t>=4 and t<7 and (y+17*i+x)%27<6 then t=t+(i%2==0 and 1 or -1) end
      c:px(x+i,y,wood[math.max(1,t)])
    end
  end
  strap(x,x==137 and 99 or 90,w+3,13)
  strap(x,135,w+4,13)
end
-- Concentric turned lips and recessed face of the axle.
for y=-23,23 do
  for x=-23,23 do
    local d=math.floor(math.sqrt(x*x+y*y)+.5)
    if d<=23 then
      local a=(x-y)/math.max(1,d)
      local t=({5,5,5,4,3,2,1,4,4,3,2,1,5,4,4,3,2,1,3,4,4,4,5,1})[d+1]
      if t>=3 then t=t+(a>1.17 and 2 or a>.28 and 1 or a<-.6 and -1 or 0) end
      if d==17 and a<-.7 then t=4 end
      c:px(137+x,25+y,gold[t])
    end
  end
end
for i=0,7 do
  local a=i*math.pi/4
  stud(137+math.floor(20*math.cos(a)+.5),25+math.floor(20*math.sin(a)+.5),1)
end
stud(137,25,4)
-- Half-round glass reservoir and its liquid meniscus.
strap(137,32,5,6)
for y=0,18 do
  for x=-18,18 do
    local d=math.sqrt(x*x+y*y)
    if d<18.5 then
      local col=x<0 and "iron" or "iron_l"
      if y>=6 then col=y>12 and "violet" or "berry" end
      if y==6 or y==5 and math.abs(x)>10 then col="bloom" end
      if d>17.5 then col=ink
      elseif d>15 then col=x>8 and "brass_l" or "brass"
      elseif d>14 then col="leather_d"
      elseif d>12.8 then col="ice" end
      c:px(x+137,y+50,col)
    end
  end
end
for _,x in ipairs({118,156}) do stud(x,51,3) end
c:fill(132,38,11,16,"iron")
c:fill(138,38,4,16,"iron_l")
c:path({{141,39},{141,47},{144,50},{149,50},{149,53},{147,55}},"white")
c:path({{133,39},{133,47},{130,50},{125,50}},"ice")
c:line(142,56,147,56,"rose")
c:line(129,60,131,61,"bloom")
c:px(133,59,"rose")
strap(137,37,6,5)
-- Twisted line and double ferrule.
stud(125,36,4)
for x=0,125 do
  for j=0,7 do
    local k=(x-j)%6
    local t=({3,5,6,5,4,3})[k+1]
    if j>3 then t=t-2 end
    if j==0 or j==7 then t=1 end
    c:px(x,32+j,gold[t])
  end
end
for _,x in ipairs({94,99}) do strap(x,31,2,10) end
return s

-- Old Waterline, 164 x 128. A shoal trader under one sunlit sail, in profile.
local pal={table.unpack((require("palette")))}
for _,p in ipairs({
  {"keel","#2f3050"},{"oak","#503852"},{"grain","#7e4752"},{"bronze","#aa5750"},
  {"copper","#d97b50"},{"rim","#ffa961"},{"glint","#fff6bc"},
  {"flax","#ed965a"},{"dye","#ffc069"},{"gold","#ffd77b"},{"silk","#ffe89c"},
  {"pool","#305379"},{"sea","#357687"},{"foam","#86c0b9"}
}) do pal[#pal+1]=p end
local s=px.sprite{w=164,h=128,palette=pal}
local c=s:layer("skiff")
local function round(n) return math.floor(n+.5) end
local function band(x,y,w,col) c:fill(x,y,w,1,col) end

-- Stays and the little swallowtail above the yard.
c:path({{12,85},{57,51},{108,8},{123,42},{146,84}},"oak")
c:path({{108,5},{98,5},{88,2},{82,2},{73,5},{65,5},{72,8},{65,11},{75,11},{84,8},{89,8},{99,10},{108,8}},"keel",true)
c:poly({{106,5},{98,5},{88,2},{82,2},{73,5},{66,5},{73,8},{67,11},{75,11},{84,8},{89,8},{99,10},{106,8}},"sea")
c:path({{74,6},{83,3},{87,3},{98,6},{105,6}},"foam")
c:line(106,4,106,94,"keel")
c:fill(107,4,3,91,"grain")
c:fill(109,5,1,86,"rim")
c:circle(108,4,3,"oak",true)
c:circle(109,3,2,"brass",true)
c:line(109,2,110,3,"glint")
for _,y in ipairs({10,68,83}) do
  c:fill(104,y,8,5,"keel")
  for i,t in ipairs({"bronze","brass","brass_l","glint","rim","brass_d"}) do
    c:fill(104+i,y+1,1,3,t)
  end
  band(105,y+3,4,"bronze")
  band(107,y,5,"silk")
end

-- The leech curves in above the clew. Each bolted panel has a rolled
-- lower seam following the belly of the cloth.
local cloth={"bronze","copper","flax","dye","gold","silk","glint"}
for x=16,103 do
  local t=(103-x)/87
  local top=round(13+57*t^.81)
  local foot=round(69+3*t+7*math.sin(math.pi*t))
  c:px(x,top-2,"oak")
  c:px(x,top-1,"copper")
  for y=top,foot do
    local f=(y-13)/56
    local seam=(f-.132*math.sin(math.pi*t)-.05*t)*5
    local roll=seam%1
    local light=5.9-2.8*t+math.sin(t*7)*.53
    if roll>.73 then light=light-.7 elseif roll<.15 then light=light+.48 end
    if roll>.91 then light=light-1.1 end
    if y-top<4 then light=light-1.6 end
    if y==top then light=6 end
    if foot-y<5 then light=light-1.9 end
    if foot-y==5 then light=light+.9 end
    if foot-y==1 then light=light+1 end
    if y==foot then light=1 end
    if x>=99 then light=light-1.8 end
    if x==101 or x==103 then light=7 end
    c:px(x,y,cloth[math.max(1,math.min(7,round(light)))])
  end
end
for y=16,67,10 do
  band(102,y,6,"oak")
  band(103,y-1,4,"rim")
end
c:path({{9,73},{31,78},{52,81},{73,81},{105,73}},"keel")
c:path({{9,72},{31,77},{52,80},{73,80},{105,72}},"copper")
c:line(11,73,28,92,"oak")
c:line(110,16,130,92,"grain")

-- Slatted casks and a bound tarpaulin.
for _,p in ipairs({{33,82},{46,84},{118,80}}) do
  local x,y=table.unpack(p)
  c:fill(x,y,12,14,"oak")
  c:fill(x+3,y+1,8,12,"grain")
  for i=4,10,3 do c:fill(x+i,y,2,13,i==10 and "copper" or "bronze") end
  for i=0,10,5 do
    band(x,y+i,12,"keel")
    band(x+8,y+i,4,"brass")
  end
  band(x+2,y,10,"rim")
end
c:poly({{60,96},{64,87},{70,86},{74,83},{90,83},{98,87},{102,96}},"pool")
c:path({{65,87},{73,86},{76,84},{90,84},{96,87},{98,91}},"sea")
c:path({{82,84},{91,84},{95,86}},"foam")
for _,x in ipairs({71,89}) do c:line(x,84,x-2,94,"brass") end

-- Planks sweep up to the stem. A hammered copper lip picks up the sun.
for x=8,151 do
  local rise=math.max((55-x)/47,(x-94)/57,0)
  local rail=round(94-13*rise^2)
  local depth=math.min(108,round(rail+2+math.min(x-8,151-x)*1.3))
  local wood={"rim","bronze","grain","keel","oak","grain","grain","oak","keel","oak","oak","oak","keel"}
  for y=rail,depth do
    local d=y-rail
    local col=wood[d+1] or "keel"
    if d==0 and (x>115 or x<20) then col="silk" end
    if d==2 and (x>110 or x<40) then col="copper" end
    if d==5 and x%29<13 then col="bronze" end
    if d==6 and x%15==2 then col="rim" end
    if d==9 and x>123 then col="copper" end
    c:px(x,y,col)
  end
end
c:poly({{122,97},{141,84},{147,76},{148,71},{155,73},{152,85},{142,96},{130,103}},"oak")
c:circle(150,75,7,"oak",true)
c:circle(151,75,6,"copper",true)
c:circle(150,76,4,"keel",true)
c:circle(151,77,2,"brass",true)
c:px(152,76,"glint")
c:path({{119,93},{134,89},{144,83},{146,80}},"gold")
c:path({{120,102},{133,98},{144,92},{152,84},{156,78},{156,73},{153,70},{148,70},{146,72}},"copper")
c:path({{130,101},{141,96},{149,89},{154,83},{157,76},{156,72},{153,69},{148,69}},"silk")
c:path({{141,89},{149,83},{151,80}},"rim")
c:line(8,81,18,96,"bronze")
c:line(10,82,20,96,"rim")

-- Broken water catches a few pale flecks of the sail through the hull shadow.
for _,p in ipairs({
 {14,108,32},{50,108,94},{29,109,96},{42,110,64},{111,110,18},
 {23,112,38},{66,112,39},{120,112,14},{49,113,49},{75,115,41},
 {32,116,28},{62,116,7},{39,119,38},{88,119,11},{102,120,21},
 {50,123,18},{74,124,11},{92,126,9}
}) do band(p[1],p[2],p[3],p[2]<114 and "keel" or "pool") end
for _,p in ipairs({
 {5,107,17},{24,107,4},{131,107,22},{156,107,4},{117,109,14},
 {40,110,10},{142,111,12},{81,113,17},{105,113,7},{125,115,12},
 {61,117,15},{99,118,9},{38,121,7},{84,121,13},{69,125,9}
}) do band(p[1],p[2],p[3],p[2]<112 and "glint" or "rim") end
return s

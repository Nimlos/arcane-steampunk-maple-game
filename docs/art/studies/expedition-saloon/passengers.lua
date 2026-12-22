-- Furnishings aboard the koi. Independent guests sit in front of this layer.
-- Keep x196..365 entirely transparent so the crossing reads through the glass.
local p={table.unpack((require("palette")))}
for _,v in ipairs({
  {"wine","#7c254b"},{"rose","#c84672"},{"blush","#fc95a9"},
  {"light","#ffe0a6"},{"sun","#fff7c0"},{"gold","#ffc451"},
  {"teal","#123958"},{"velvet","#1c6280"},{"edge","#448fa3"},
  {"leaf","#568249"},{"amber","#d57b2c"},{"steam","#fff9dca0"}
}) do p[#p+1]=v end
local s=px.sprite{w=640,h=272,palette=p}
local c=s:layer("luggage")
local ink,shade,honey,sun,gold,cream="outline","hair_d","amber","sun","gold","linen_l"
local function gilt(x,y,w)
  c:fill(x,y,w,4,ink)
  c:fill(x+1,y,w-2,2,"leather_l")
  c:line(x+1,y,x+w-2,y,gold)
  c:line(x+1,y,x+w//3,y,sun)
end
local function bag(x,y,w,h,t)
  c:rect(x+w//2-3,y-h-3,7,5,ink)
  c:line(x+w//2-2,y-h-3,x+w//2+2,y-h-3,"linen")
  c:fill(x,y-h,w,h,ink)
  c:fill(x+1,y-h+1,w-2,h-2,t)
  c:fill(x+1,y-h+1,w-2,1,"skin")
  c:fill(x,y-h+4,w,1,"leather_d")
  for _,u in ipairs({x+3,x+w-5}) do
    c:fill(u,y-h+1,2,h-2,"leather_d")
    c:line(u,y-h+1,u,y-2,"brass")
    c:fill(u,y-h+4,2,2,sun)
  end
end
gilt(109,199,70)
bag(112,199,23,14,"hair_l")
bag(136,199,19,10,"linen_d")
bag(156,199,19,15,"teal")
for x=111,177,22 do
  c:fill(x,191,2,10,"leather")
  c:line(x,191,x,199,gold)
  c:px(x,190,sun)
end
c:line(110,193,177,193,gold)
c:fill(153,196,5,9,"light")
c:px(155,197,shade)
c:line(154,200,156,200,"linen_d")
bag(442,272,18,19,"leather_l")
bag(457,272,13,10,"wine")
-- Two fluted legs and a velvet seat.
for _,x in ipairs({372,433}) do
  c:fill(x,257,4,15,shade)
  c:line(x+1,257,x+1,270,gold)
  c:fill(x-1,268,6,2,honey)
end
c:fill(369,244,71,16,ink)
c:rect(370,245,69,14,gold)
c:fill(371,246,67,10,"teal")
c:fill(372,246,65,6,"velvet")
c:fill(371,255,67,3,"velvet")
c:line(372,254,438,254,"edge")
for x=374,438,5 do c:px(x,250,"edge") end

-- Service trolley, large samovar, steam and porcelain.
c=s:layer("service")
local function cup(x,y)
  c:ellipse(x,y-1,5,1,"linen",true)
  c:rect(x+2,y-6,4,4,cream)
  c:fill(x-3,y-6,6,5,cream)
  c:fill(x-2,y-5,2,3,sun)
  c:line(x-2,y-6,x+2,y-6,"leather")
  c:line(x-2,y-3,x+2,y-3,"brass")
end
cup(150,248)
c:fill(101,248,29,18,ink)
c:rect(102,249,27,14,honey)
c:fill(103,250,25,12,"hair")
gilt(99,247,33)
for i=-2,2 do
  c:line(115,262,115+i*4,252+math.abs(i)*2,gold)
end
for _,x in ipairs({104,126}) do
  c:circle(x,266,5,ink,true)
  c:circle(x,266,4,gold)
  c:line(x-3,266,x+3,266,"brass")
  c:line(x,263,x,269,"brass")
  c:px(x,266,sun)
end
gilt(108,243,11)
c:ellipse(113,236,7,9,shade,true)
c:ellipse(113,236,6,8,honey,true)
c:ellipse(111,235,3,7,gold,true)
c:line(110,232,110,239,sun)
gilt(106,228,15)
c:circle(113,226,2,gold,true)
c:path({{107,240},{103,234},{101,234},{102,237},{107,241}},gold)
c:path({{119,233},{123,231},{123,235},{119,239}},gold)
local curve=require("arcane.curves").cubic
c:path(curve({113,221},{123,215},{104,213},{114,207},32),"steam")
cup(125,247)

-- A small flower table.
gilt(466,254,29)
for _,x in ipairs({469,490}) do
  c:fill(x,257,3,15,shade)
  c:line(x,257,x,270,honey)
end
cup(487,254)
c:ellipse(476,248,4,6,"teal",true)
c:ellipse(475,248,2,5,"edge",true)
c:line(474,244,478,244,gold)
for i=-3,3 do
  local x,y=476+2*i,234+i*i
  c:line(476,243,x,y,"leaf")
  c:circle(x,y,2,i%2==0 and "rose" or "coat_l",true)
  c:line(x-1,y,x,y-1,"blush")
  c:px(x,y,sun)
end

-- Telescope on a brass tripod, held at the observer's eye.
for i=-1,1 do
  local x=596+i*10
  c:line(596,235,x,271,ink)
  c:line(595,235,x-1,271,"leather_l")
  c:line(595,237,x-1,268,gold)
  c:fill(x-2,269,4,3,ink)
end
for j=-2,2 do
  c:line(582,235+j,609,229+j,({ink,sun,gold,honey,ink})[j+3])
end
for _,x in ipairs({585,593,605,609}) do
  local y=235-(x-582)//4
  c:fill(x,y-4,3,8,shade)
  c:line(x,y-3,x,y+2,gold)
  c:px(x,y-3,sun)
end
c:line(611,226,611,231,"rune_l")
s:tag("Passengers",1,1)
s:duration(1,1000)
return s

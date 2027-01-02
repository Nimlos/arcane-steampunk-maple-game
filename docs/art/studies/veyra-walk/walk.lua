-- Veyra's upper walks. A 128 × 24 side view in the summer sun.
-- A strip of sea-green enamel sits under a continuous brass tread.
-- Visual target: veyra-v3
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"ink","#25192d"},    {"plum","#45243a"},    {"wine","#713039"},
  {"umber","#87422a"},  {"bronze","#aa5320"},  {"copper","#d87522"},
  {"amber","#f99b21"},  {"gold","#ffbf2c"},    {"honey","#ffda57"},
  {"wax","#fff396"},    {"sun","#fffce3"},
  {"deep","#18233c"},   {"inlet","#143f50"},   {"tide","#086064"},
  {"jade","#098780"},   {"lagoon","#12ac97"},  {"foam","#63e3bf"},
}) do palette[#palette+1]=colour end
local metal = require("arcane.materials")
local brass = {"umber","bronze","copper","amber","gold","wax"}
local s = px.sprite{w=128,h=24,palette=palette}
local c = s:cel("terrain",1)
local function bands(x,y,w,...)
  for i,tone in ipairs({...}) do c:fill(x,y+i-1,w,1,tone) end
end

-- The enamel picks up cool, broken reflections from the falls.
bands(4,4,120,"deep","tide","jade","inlet","copper","ink")
for _,p in ipairs({{18,13},{36,7},{52,4},{74,9},{99,8}}) do
  local x,w = table.unpack(p)
  c:fill(x+2,5,w-1,1,"jade")
  c:fill(x+1,6,w,1,"lagoon")
  c:fill(x+1,6,w//2,1,"foam")
  c:fill(x,7,w-2,1,"tide")
  c:fill(x-1,8,w+1,1,"gold")
end

-- The inner arches die back early to give the travel signs and
-- passing heads room below. The left rib catches direct sunlight.
local function knee(x)
  for _,d in ipairs({-1,1}) do
    local outer = (x < 64) == (d < 0)
    local reach = outer and {13,10,7,5} or {30,21,13,7}
    local function rib(y,n,tone)
      c:fill(x+(d<0 and 1-n or 1),y,n,1,tone)
    end
    for i,n in ipairs(reach) do
      local y = i+8
      rib(y,n,"ink")
      rib(y,reach[i+1] or 3,d<0 and "copper" or "bronze")
      rib(y,reach[i+2] or 3,d<0 and "honey" or "amber")
      rib(y,reach[i+3] or 3,"plum")
    end
  end
  bands(x-3,9,8,"wine","bronze","copper","wine")
  c:fill(x-2,9,1,3,"gold")
  c:fill(x+2,9,1,3,"umber")
  c:fill(x-2,12,6,1,"plum")
  c:fill(x-1,13,4,1,"ink")
end
knee(13)
knee(113)

-- Three flared brass straps. The outside two continue into the ribs.
for _,x in ipairs({13,63,113}) do
  bands(x-7,4,16,"plum","deep")
  bands(x-5,5,12,"umber","deep")
  bands(x-3,5,8,"gold","bronze","deep","wine")
  bands(x-2,4,6,"wine","gold","amber","copper","bronze")
  c:fill(x-2,5,1,3,"honey")
  c:fill(x+3,5,1,3,"umber")
  c:fill(x-1,6,4,3,"wine")
  c:fill(x-1,6,3,2,"gold")
  c:fill(x-1,6,2,1,"sun")
  c:px(x+1,7,"copper")
end

-- Light across four plates. Leave the top row level across every seam.
bands(0,0,128,"wax","gold","amber","copper")
for _,p in ipairs({{0,28,8,7},{28,36,13,5},{64,36,9,12},{100,28,10,4}}) do
  local x,w,g,n=table.unpack(p)
  local r=x+w-1
  bands(x,0,1,"gold","bronze","wine","plum")
  bands(x+1,0,1,"sun","wax","gold","amber")
  bands(r,0,1,"honey","amber","copper","bronze")
  c:fill(x+2,1,w//3,1,"honey")
  c:fill(x+g-2,0,n+2,1,"sun")
  c:fill(x+g-1,1,n,1,"wax")
  c:fill(x+g-2,2,n,1,"honey")
  c:fill(x+g-3,3,n+3,1,"gold")
  if x>0 then metal.rivet(c,x+3,2,brass,true) end
  if r<127 then metal.rivet(c,r-3,2,brass,false) end
end

-- Raised end plates, turned over a recessed bronze return.
for _,x in ipairs({0,118}) do
  bands(x,4,10,"plum","wine","bronze","umber","plum")
end
for _,x in ipairs({0,120}) do
  bands(x,1,8,"honey","gold","amber","copper","copper","bronze","wine","ink")
  c:fill(x+1,1,1,5,"wax")
  c:fill(x+2,2,1,4,"honey")
  c:fill(x+6,2,1,5,"umber")
  c:fill(x+7,1,1,7,"plum")
  c:fill(x+3,3,3,3,"wine")
  c:fill(x+3,3,2,2,"honey")
  c:px(x+3,3,"sun")
  c:fill(x,1,1,7,"ink")
end
c:px(0,0,"ink")
c:px(127,0,"ink")
return s

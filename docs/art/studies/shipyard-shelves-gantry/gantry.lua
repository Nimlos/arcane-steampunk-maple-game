-- Shipyard Shelves, 128 x 28. Sunlit one-way deck seen from the quay.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"slate","#394158"}, {"wet","#514653"}, {"oak","#785754"},
  {"cut","#ab7659"}, {"amber","#d59866"}, {"lit","#efbd85"},
  {"edge","#ffdfac"}, {"mana","#64359d"}, {"glint","#c48bff"}
}) do palette[#palette+1] = colour end
local s = px.sprite{w=128, h=28, palette=palette}
local c = s:cel("terrain",1)

-- Paired spars meet on a shorter tie beam. The decking shadows their shoulders.
for _,x in ipairs({26,64,102}) do
  for _,dir in ipairs({-1,1}) do
    for i=0,19 do
      local y = 8 + (14*i+9)//19
      local face = dir == -1 and "cut" or "oak"
      local bevel = dir == -1 and "lit" or "amber"
      local u = x + dir*(19-i)
      c:fill(u,y,1,6,"pants_d")
      c:fill(u,y+1,1,3,i<6 and "wet" or face)
      c:px(u,y,i<6 and "slate" or bevel)
      c:px(u,y+4,"wet")
    end
  end
end
local function timber(x,y,w,tones)
  for i,tone in ipairs(tones) do c:fill(x,y+i-1,w,1,tone) end
end
timber(21,21,86,{"cut","oak","wet","wet","slate","pants_d"})
for _,x in ipairs({26,64,102}) do
  timber(x-4,20,9,{"lit","amber","cut","cut","oak","wet","pants_d","pants_d"})
  c:circle(x,23,2,"hair_d",true)
  c:circle(x,23,1,"brass",true)
  c:px(x,22,"edge")
end

-- Long front bearer and individual deck boards with checked grain.
timber(3,5,122,{"oak","cut","amber","cut","oak","wet","pants_d"})
for _,q in ipairs({{11,8,14},{34,7,9},{60,8,21},{89,7,8},{105,8,6}}) do
  local x,y,w = table.unpack(q)
  c:fill(x,y,w,1,"oak")
  c:fill(x+3,y-1,w//2,1,"lit")
end
local ends = {8,23,42,58,77,91,109,120}
for i=2,#ends do
  local x,w = ends[i-1],ends[i]-ends[i-1]
  timber(x,0,w,{"edge","lit",i%2==0 and "amber" or "lit","amber","cut","wet"})
  c:fill(x,0,1,5,"oak")
  c:fill(x+1,1,1,3,"edge")
  c:fill(x+w-4,3,4,1,"cut")
  c:fill(x+4,2,w//3,1,"lit")
end

-- Folded brass shoes and inset violet fasteners.
for _,x in ipairs({0,118}) do
  timber(x,0,10,{"edge","brass_l","brass","brass","brass","brass","brass",
                 "brass_d","brass_d","hair_d"})
  c:fill(x,1,1,8,"brass_d")
  c:fill(x+1,1,1,6,"brass_l")
  c:fill(x+9,1,1,9,"hair_d")
  c:circle(x+5,5,3,"hair_d",true)
  c:circle(x+5,5,2,"mana",true)
  c:line(x+4,5,x+5,4,"glint")
  c:px(x+4,4,"linen_l")
end
return s

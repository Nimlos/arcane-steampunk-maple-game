-- Fern Pools, 640x10 at (0,308). The wet contact of the bank with the
-- current. Adapted from the sheltered pockets in Glasswater Waterline.
local palette = {table.unpack((require('palette')))}
for _, colour in ipairs({
  {'wet','#171f40bc'}, {'deep','#102948d8'}, {'lap','#224870'},
  {'wake','#306294'}, {'sky','#579aca'}, {'glass','#91d7f0'},
  {'flash','#dcfaff'},
}) do palette[#palette+1] = colour end
local s = px.sprite{w=640,h=10,palette=palette}
local c = s:cel('shore',1)

-- Vary the reflected shadow above the seam with the foot of the wall.
for x=0,639 do
  local h = math.floor(2.5 + math.sin(x/17) + .6*math.cos(x/6))
  c:fill(x,6-h,1,h,'wet')
  c:px(x,5,'deep')
end
c:fill(0,6,640,1,'lap')

-- Each break catches a little reflected sky. The brightest slivers sit
-- under the two open gaps in the canopy and the falling water.
for _,v in ipairs({
  {4,17},{31,28},{69,13},{86,23},{123,8},{141,39},{187,15},
  {211,7},{227,31},{263,20},{302,9},{317,28},{361,17},{386,38},
  {427,13},{452,7},{475,23},{507,12},{524,30},{573,12},{596,35},
}) do
  local x,w = table.unpack(v)
  c:fill(x,6,w,1,'wake')
  c:fill(x+2,6,w//2,1,'sky')
  c:fill(x+w-4,6,2,1,'sky')
  c:fill(x+w//2,8+x%2,3+w//5,1,'wake')
  if w>=20 then
    c:fill(x+4,6,w//3,1,'glass')
    c:fill(x-3,5,5,1,'sky')
    c:fill(x+w-9,8,4,1,'sky')
  end
end
for _,x in ipairs({94,146,153,232,247,269,391,401,414,433,529}) do
  c:fill(x,6,2+x%4,1,'flash')
  c:fill(x-4,9,1+x%3,1,'glass')
end
return s

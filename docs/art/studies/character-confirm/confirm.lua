-- Shared attribute confirmation plate. Draw all state and controls separately.
local w, h = 332, 218
local s = px.sprite{w=w, h=h, palette={
  {"ink", "#0b0818"}, {"plum", "#130f24"}, {"band", "#19132c"},
  {"lip", "#402941"}, {"patina", "#744638"}, {"brass", "#b67e46"},
  {"light", "#e3aa5b"},
}}
local c = s:layer("Case")
local function plate(inset, cuts, colour)
  for y=inset,h-1-inset do
    local x = inset + (cuts[math.min(y,h-1-y)-inset+1] or 0)
    c:fill(x,y,w-2*x,1,colour)
  end
end
plate(0, {10,7,5,4,3,2,2,1,1,1}, "ink")
plate(1, {9,6,4,3,2,2,1,1,1}, "brass")
c:fill(10,1,w-20,1,"light")
c:fill(10,h-2,w-20,1,"patina")
plate(2, {8,5,3,2,2,1,1,1}, "band")
plate(5, {6,4,3,2,1,1}, "patina")
plate(6, {5,3,2,1,1}, "plum")

c = s:layer("Inlay")
-- A split leaf along each rail, springing from a single corner stud.
local leaf = {
  "       pbbbbbbbbpppp",
  "     pbhhhbbpp",
  "    pbbbp",
  "   pbbp  ppbbbpp",
  "  pbp  pbblbbp",
  " pbp pbblbp",
  " p  pbpp",
}
local metal = {p="patina", b="brass", l="light"}
for _,left in ipairs({true,false}) do
  for _,top in ipairs({true,false}) do
    local function dot(x,y,k)
      c:px(left and x or w-1-x,top and y or h-1-y,k)
    end
    for j,row in ipairs(leaf) do
      for i=1,#row do
        local key = row:sub(i,i)
        if key ~= " " then
          dot(i+2,j+3,metal[key] or (top and "light" or "brass"))
          dot(j+3,i+2,metal[key] or (left and "light" or "brass"))
        end
      end
    end
    for y=-2,2 do
      for x=-2,2 do
        if x*x+y*y <= 5 then
          dot(7+x,7+y,x+y<0 and "light" or "patina")
        end
      end
    end
    dot(7,7,"ink")
  end
  local function line(x,y,n,k)
    c:fill(left and x or w-x-n,y,n,1,k)
  end
  line(14,23,18,"patina")
  line(22,22,8,"brass")
  for y=-3,3 do
    local d = 3-math.abs(y)
    line(35-d,23+y,2*d+1,"brass")
  end
  line(35,23,1,"light")
  line(41,23,2,"patina")
  for _,y in ipairs({60,178}) do
    line(19,y,w/2-19,"lip")
    line(19,y,24,"patina")
    line(17,y-1,2,"brass")
    line(17,y,2,"patina")
  end
end
return s

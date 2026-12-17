-- Character identity. Both lines of type are live.
local s = px.sprite{w=138, h=46, palette={
  {"ink", "#171029"}, {"patina", "#532c32"}, {"bronze", "#9d5927"},
  {"brass", "#dd9133"}, {"gold", "#ffcd5c"}, {"shine", "#fff2bc"},
  {"indigo", "#19142e"}, {"edge", "#251c3b"}, {"shade", "#110e24"},
}}
local c = s:cel("nameplate",1)
local function pair(x,y,colour)
  c:px(x,y,colour)
  c:px(137-x,y,colour)
end

-- Stepped shoulders and inset enamel.
local shoulder = {18,15,13,12,11,10,10,9,8,7,7,6,6,5,5,4,4,4,4,4}
for y=6,45 do
  local rise = math.min(y-6,45-y)
  local left = shoulder[rise+1]
  for x=left,68 do
    local depth = math.min(x-left,rise)
    local upper = y < 26
    local colour = "indigo"
    if depth == 0 then colour = "ink"
    elseif depth == 1 then colour = upper and "gold" or "bronze"
    elseif depth == 2 then colour = upper and "brass" or "gold"
    elseif depth == 3 then colour = "patina"
    elseif depth == 4 then colour = upper and "shade" or "edge"
    elseif x < 15 then colour = "edge" end
    pair(x,y,colour)
  end
end
for x=19,25 do pair(x,7,"shine") end
for x=32,49 do pair(x,43,"brass") end

local paint = {i="ink", p="patina", b="bronze", a="brass", g="gold", w="shine"}
local function stamp(x,y,rows)
  for j,line in ipairs(rows) do
    for k=1,#line do
      local colour = paint[line:sub(k,k)]
      if colour then pair(x+k-1,y+j-1,colour) end
    end
  end
end

-- Fan crest. Dark cuts separate three leaves on each side.
stamp(54,0,{
  "............iii",
  ".......iiigigwg",
  "......igwagigga",
  "..iigggibagaiga",
  ".iggaaaapbgaiba",
  "igabppbaapbaipa",
  "ibpiigggaapbapb",
  "....ipbbaagpagg",
  "........ippbaga",
  "...........ipab",
})
-- Winged pivot on each end.
stamp(0,19,{
  "....ii.....",
  "....igi....",
  "....iwai...",
  "....igaip..",
  "...iibgbiii",
  ".iiggiagagi",
  "igawabgwgbi",
  ".ibbaigabi.",
  "...ipbaipi.",
  "....igaip..",
  "....iai....",
  "....ib.....",
  "....i......",
})
for x=14,36 do
  pair(x,26,x < 27 and "bronze" or "patina")
end
stamp(35,25,{"..a..","agwgb","..b.."})
return s

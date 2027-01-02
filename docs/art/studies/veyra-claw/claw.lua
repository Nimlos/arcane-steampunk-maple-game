-- Edda's suspended brass claw, 80 × 56 in side elevation.
-- Visual target: veyra-v3
-- The host carries the two plates together. The crate is a separate layer.
local motion = require("arcane.motion")
local lighting = require("arcane.lighting")
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"ink","#25192d"},    {"plum","#45243a"},    {"wine","#713039"},
  {"umber","#87422a"},  {"bronze","#aa5320"},  {"copper","#d87522"},
  {"amber","#f99b21"},  {"gold","#ffbf2c"},    {"honey","#ffda57"},
  {"wax","#fff396"},    {"sun","#fffce3"},
  {"iris","#a447ff"},   {"soft","#9d62ffac"},  {"flare","#9518fa30"},
  {"lilac","#c48bff"},  {"pearl","#f4cbff"},   {"spark","#fffaff"},
  {"wake","#6608e681"}, {"veil","#7c10e74f"},  {"haze","#940ffc26"},
  {"vapour","#8708f912"}, {"aura","#750bffbb"}, {"rim","#ffcfffef"},
  {"edge","#ffebffbf"}, {"light","#f8baff9c"}, {"trace","#d578ff88"},
}) do palette[#palette+1]=colour end
local s = px.sprite{w=80,h=56,palette=palette}
local key = {
  i="ink", p="plum", w="wine", u="umber", b="bronze", c="copper",
  a="amber", g="gold", h="honey", y="wax", s="sun",
}

-- Opposing castings. Read each scanline from left to right on both
-- plates so the bevels catch the sun from the same side.
local casting = {
  {16, "iiiiiii",       "iiiiiii"},
  {14, "iiyyyhghi",     "iahhyyyii"},
  {12, "iiysshhggai",   "iagghhyyhii"},
  {11, "iysyhggaabwi",  "iwbcagghyyhi"},
  {10, "iyshggacbupi",  "ipwbcagghyhi"},
  { 9, "iyhggacbwpi",   "ipwbcagghhi"},
  { 8, "iyhgacbupi",    "ipwbcagghi"},
  { 7, "iyhgacbui",     "iubcaggai"},
  { 6, "ihhaggbwi",     "iwbgagghi"},
  { 5, "ihgcwgbwi",     "iwbgwcagi"},
  { 5, "igcygpawi",     "iwagycagi"},
  { 5, "ibwgpbabi",     "ibabpgwbi"},
  { 6, "iippbgbi",      "ibgbppii"},
  { 8, "iygcwi",        "iwcagi"},
  { 6, "iihgacwi",      "iwcagcii"},
  { 6, "ihggacwi",      "ihacbbui"},
  { 6, "iyggacbi",      "ihgacbui"},
  { 6, "iyggacbi",      "ihgacbui"},
  { 7, "ihgacbwi",      "ihgacbwi"},
  { 7, "ihgacbwi",      "ihgacbwi"},
  { 8, "igacbwi",       "igacbwi"},
  { 8, "igacbuui",      "igacbuui"},
  { 9, "igacbwi",       "igacbwi"},
  {10, "ihacbui",       "ihacbui"},
  {10, "ighacwi",       "ihgcbwi"},
  {11, "ighacwi",       "ihgcbwi"},
  {12, "icgacwi",       "igacbwi"},
  {13, "icacui",        "igacui"},
  {14, "ibcui",         "iacui"},
  {15, "ibcui",         "iacui"},
  {16, "iuci",          "icui"},
  {17, "iwi",           "iwi"},
  {18, "ii",            "ii"},
}
local function plates(c)
  for n,row in ipairs(casting) do
    local x,l,r=table.unpack(row)
    assert(#l==#r,n)
    c:grid(x,n+7,{l},key)
    c:grid(80-x-#r,n+7,{r},key)
  end
  -- Rolled rims and domed pins echo the winder's bosses.
  for _,x in ipairs({22,57}) do
    c:grid(x-5,4,{
      "...iiiii...",
      "..iyyyhgi..",
      ".iygpppaci.",
      "iygpshhpwci",
      "ihpyyggapci",
      "igphgggcpbi",
      "iapaggaapbi",
      "icbpaccpuui",
      ".iabpppuci.",
      "..icccubi..",
      "...iiiii...",
    },key)
  end
end

local halo=s:cel("glow",1)
s:cel("charge",1)
local brass=s:cel("brass",1)
plates(brass)

-- The bottom strand stays just below the floorboards of the crate.
local arc={}
local half={39,40,41,41,42,42,43,43,44,44,44,45,45,45,45,46,46,46,46,46,46,46}
for x=18,61 do
  arc[#arc+1]={x,half[math.min(x,79-x)-17]}
end

-- Keep the electric rim tight against the ink. Let the falloff thin
-- at the outer edges of the cel even when the plates are fully lit.
local contour={table.unpack(arc)}
for y=0,55 do
  for x=0,79 do
    if brass:get(x,y)=="ink" then contour[#contour+1]={x,y} end
  end
end
local spill={{7,"vapour"},{5.5,"haze"},{4.3,"veil"},{3.1,"wake"},{2.1,"aura"},{1.1,"rim"}}
lighting.glow(halo,contour,spill)
lighting.glow(halo,arc,{{1.1,"iris"}})
halo:map(function(x,y,k)
  if not k then return end
  local margin=math.min(x,79-x,y)
  if margin==0 then return false end
  if margin==1 then return "vapour" end
  if margin==2 and k~="vapour" then return "haze" end
end)
halo:path(arc,"pearl")

local function effect(frame,phase)
  local c=s:cel("charge",frame):clear()
  local glint=s:cel("reflections",frame):clear()
  local n=frame-1
  local index=math.floor(1.5+(#arc-1)*motion.pulse(phase))
  local ox,oy=table.unpack(arc[index])
  -- Each pass swells as the light reaches the bottom of the arc.
  local pulse=motion.pulse(phase*2)
  lighting.glow(c,{{ox,oy}},{{5+pulse,"flare"},{3,"trace"},{2,"soft"}})
  for i,p in ipairs(arc) do
    local strength=math.abs(index-i)
    if strength<8 then
      local x,y=table.unpack(p)
      c:px(x,y+1,strength<4 and "lilac" or "trace")
      c:px(x,y-1,strength<4 and "lilac" or "trace")
      c:px(x,y,strength<6 and "spark" or "pearl")
    end
  end
  c:line(ox,oy-2,ox,oy+2,"spark")
  if pulse>.8 then
    c:line(ox-2,oy,ox+2,oy,"spark")
    c:px(ox,oy-3,"pearl")
    c:px(ox-1,oy-1,"pearl")
    c:px(ox+1,oy+1,"pearl")
  end
  c:px(ox,oy+3,"light")

  if index<=6 or index>#arc-6 then
    local left=index<=6
    glint:px(left and 18 or 61,39,"lilac")
    glint:px(left and 17 or 62,38,"pearl")
    glint:px(left and 16 or 63,37,"amber")
  end

  -- Small motes drift up the outside while the current crosses below.
  for _,p in ipairs({
    {11,12,2}, { 3,26,12}, { 8,37,8}, {15,46,0}, {29,51,5},
    {68,12,7}, {76,27, 4}, {71,37,1}, {64,45,9}, {51,51,13},
  }) do
    local x,y,a=motion.particle(phase+p[3]/16,p[1],p[2],0,-5,1)
    if a>.1 then c:px(x,y,a>.4 and "spark" or "light") end
    if a>.6 then
      lighting.glow(c,{{x,y}},{{1.6,"veil"}})
      local k=a>.82 and "spark" or "edge"
      c:line(x,y-1,x,y+1,k)
      c:line(x-1,y,x+1,y,k)
    end
    if a>.82 then
      c:px(x,y-2,"pearl")
      c:px(x,y+2,"pearl")
    end
  end
  -- The fruit baskets cover the tips at the lock. Flash the high pins.
  if n>=11 and n<=14 then
    for _,x in ipairs({20,55}) do
      local r=({1,4,2,1})[n-10]
      glint:line(x-r,7,x+r,7,"sun")
      glint:line(x,7-r-1,x,7+r+1,"spark")
      if n==12 then
        glint:fill(x-1,6,3,3,"sun")
        glint:px(x-3,4,"spark")
        glint:px(x+3,10,"spark")
      end
    end
  end
end

effect(1,0)
motion.loop(s,"Claw",16,100,effect)
return s

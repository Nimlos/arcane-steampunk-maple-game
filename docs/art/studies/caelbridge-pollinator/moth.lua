-- Bellfruit Orchard pollinator, 112 x 80 at (43,0) and (1055,160).
-- The flowers in the two sprays overlap at (56,27) within this cell.
local s = px.sprite{w=112, h=80, frames=60, palette=require("palette")}
s:tag("Moth", 1, 60)

-- Thorax, in tenths of a second. Glide in under the leaf, brace for
-- a sip, then lift away in a tighter arc than the return flight.
local flight = {
  {94,43},{91,45},{88,46},{85,46},{82,45},
  {79,43},{76,40},{74,36},{72,33},{70,31},
  {68,30},{66,30},{64,29},{63,27},{62,25},
  {62,24},{61,23},{61,23},{61,24},{61,24},
  {61,24},{61,24},{61,24},{61,24},{61,24},
  {61,24},{61,24},{61,24},{61,23},{62,22},
  {62,20},{61,17},{59,14},{56,12},{53,11},
  {50,11},{48,12},{47,13},{47,14},{48,15},
  {50,16},{53,16},{56,15},{59,14},{63,13},
  {67,13},{71,14},{75,16},{79,19},{83,21},
  {87,22},{90,22},{93,22},{96,23},{98,25},
  {99,28},{100,31},{100,34},{99,37},{97,40},
}

-- Left-facing wing pairs registered at the shoulder. The cream forewing
-- carries a copper tip. The smaller shaded wing shows behind the head.
local colors = {w="linen_l", p="skin_l", c="skin_d", d="hair_l", b="linen"}
local wings = {
  {-2,-6,{
    "....cd",
    "bb.www",
    ".bp.wwp",
    ".bpwwwc",
    "..pwwd",
    "..wp",
  }},
  {-3,-4,{
    "bb....ccp",
    ".bb.wwwww",
    "..bpwwwpc",
    "...wppdc",
  }},
  {-3,-1,{
    "..bwp",
    "...pwwp",
    "....wwwwc",
    "....pwwdc",
    "......cc",
  }},
  {-2,-3,{
    "bc..wcc",
    ".bpwwwp",
    "..wwwpc",
    "...pc",
  }},
}
local function side(c,x,y,dir,pose,drink)
  local function dot(dx,dy,col) c:px(x+dir*dx,y+dy,col) end
  dot(-2,0,"linen_l")
  dot(-1,0,"hair_l")
  dot(0,0,"skin_l")
  dot(1,0,"skin_d")
  dot(2,1,"hair_l")
  dot(3,1,"skin_l")
  local wing = wings[pose]
  for j,row in ipairs(wing[3]) do
    for i=1,#row do
      local color = colors[row:sub(i,i)]
      if color then dot(wing[1]+i-1,wing[2]+j-1,color) end
    end
  end
  c:outline("outline")
  dot(-3,-1,"outline")
  dot(-4,-2,"outline")
  dot(-5,-2,"outline")
  if drink then
    c:line(x-2,y+1,56,27,"outline")
    dot(0,2,"hair_l")
    dot(1,3,"hair_l")
  end
end

local function turn(c,x,y,open)
  local wing = open and {"....pcc",".wwwwpp","wwwwpc",".ppdc"}
                     or {"..pc","..ww",".wwp",".wpc","wp"}
  for j,row in ipairs(wing) do
    for i=1,#row do
      local color = colors[row:sub(i,i)]
      if color then
        c:px(x-i,y+j-#wing,color)
        c:px(x+i,y+j-#wing,color=="w" and "p" or color)
      end
    end
  end
  c:px(x,y-1,"skin_l")
  c:px(x,y,"hair_l")
  c:px(x,y+1,"skin_d")
  c:outline("outline")
end

for i,p in ipairs(flight) do
  local t = i-1
  local c = s:cel("Moth",i)
  if t==37 or t==38 or t==56 or t==57 then
    turn(c,p[1],p[2],t==38 or t==57)
  else
    local dir = (t>38 and t<56) and -1 or 1
    local pose = (t>=39 and t<56) and (t-1)%4+1 or t%4+1
    if t>=18 and t<=27 then
      pose = ({4,1,1,1,1,4,4,1,1,1})[t-17]
    end
    side(c,p[1],p[2],dir,pose,t>=17 and t<=28)
  end
  s:duration(i,100)
end
return s

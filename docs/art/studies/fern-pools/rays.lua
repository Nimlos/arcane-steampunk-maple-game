-- Fern Pools, 182 x 143 at (130,16). Morning light falls through gaps
-- in the arch. Adapted from expedition-orchard-air/sun.lua.
local p={table.unpack((require("palette")))}
for i=1,30 do
  local tint=i>25 and "#fffbd7" or i>19 and "#fff5b2" or "#ffe788"
  p[#p+1]={"light"..i,tint..string.format("%02x",8*i)}
end
local s=px.sprite{w=182,h=143,frames=1,palette=p}
local c=s:cel("sun",1)

-- Local centre at the opening, drift per row, half width, strength,
-- last row. Narrow streaks split the broad shafts beneath the leaves.
local bands={
  {13,.38,3,7,80}, {21,.49,1,13,91}, {25,.52,2,7,76},
  {31,.60,7,12,105}, {31,.61,2,11,89}, {36,.65,1,8,98},
  {42,.74,2,9,92}, {49,.79,4,10,106}, {55,.85,1,9,83},
  {64,.94,6,9,116}, {69,.99,2,8,90}, {78,1.08,2,6,88},
}
for y=1,115 do
  local depth=y-29
  local spread=1+depth/128
  local shaft={}
  for _,beam in ipairs(bands) do
    local mid=beam[1]+depth*beam[2]
    local w=beam[3]*spread
    local fade=math.max(0,1-(math.max(0,depth)/(beam[5]-29))^1.45)
    for x=math.ceil(mid-w),math.floor(mid+w) do
      local a=beam[4]*(1-math.abs(mid-x)/w)^.42*fade
      shaft[x]=(shaft[x] or 0)+a
    end
  end
  for x=1,180 do
    local dx=x-42-depth*.65
    local bloom=math.max(0,1-(dx/47)^2-((depth-6)/64)^2)
    local rise=math.min(1,y/20,x/9)
    local a=math.floor(.5+rise*(14*bloom^2+(shaft[x] or 0)))
    if a>0 then c:px(x,y,"light"..math.min(a,30)) end
  end
end

-- Sunlit flecks in the spray.
for _,pt in ipairs({
  {29,47,30},{30,48,21},{44,56,30},{52,45,28},{50,62,20},
  {59,52,30},{60,52,26},{69,68,16},{76,50,24},{87,65,21},
  {63,79,20},{41,72,17},{98,72,15},{99,73,11},{112,62,12},
}) do c:px(pt[1],pt[2],"light"..pt[3]) end
return s

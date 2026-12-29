-- Fern Pools, 47 x 60. Three backlit fronds unfurl below the canopy.
local p={table.unpack((require("palette")))}
for i,hex in ipairs({"#103f3d","#256333","#518920","#8ab318",
                     "#bedc13","#e9ef22","#fff85b","#ffffaf"}) do
  p[#p+1]={"pendant"..i,hex}
end
local s=px.sprite{w=47,h=60,frames=1,palette=p}
local function round(x) return math.floor(x+.5) end

-- From the rib outward. The sun catches the folded upper edge.
local leaf={
  {"1","2","1"},
  {"12"," 3"," 1"},
  {"12"," 32","  2","  1"},
  {"122"," 332","  32","   2","   1"},
  {"122"," 3432","  332","   23","    2","    1"},
  {"122"," 3432","  3432","   232","    32","     2","     1"},
}
local function frond(c,angle,spread,bow,length,lag,rows)
  local function rib(y)
    local t=y/length
    local wind=math.sin(angle-lag-.85*t)
    return 23+round(spread*(1-(1-t)^3)+bow*math.sin(2*math.pi*t)+2.6*t*t*wind)
  end
  for y=0,length do
    local x=rib(y)
    c:line(rib(math.max(0,y-1)),math.max(0,y-1),x,y,"pendant2")
    if y<length-4 then c:px(x+1,y,"pendant1") end
  end
  for i,row in ipairs(rows) do
    for side=-1,1,2 do
      local y=row[1]+(side==1 and 2 or 0)
      local x=rib(y)
      local size=row[side==-1 and 2 or 3]
      local light=row[4]-(side==1 and 1 or 0)
      for j,line in ipairs(leaf[size]) do
        for k=1,#line do
          local v=tonumber(line:sub(k,k))
          if v then c:px(x+side*k,y+j-1,"pendant"..(light+v)) end
        end
      end
    end
  end
  for y=1,length do
    local value=y<10 and 3 or y<18 and 5 or y<length-3 and 6 or 7
    c:px(rib(y),y,"pendant"..value)
  end
  c:px(rib(length),length+1,"pendant8")
end

for i=1,12 do
  if i>1 then s:dup_frame(1) end
  s:duration(i,200)
  local c=s:cel("Fronds",i):clear()
  local angle=(i-1)*math.pi/6
  frond(c,angle,14,1,37,.55,{
    {5,2,3,1},{9,3,4,1},{13,4,5,2},{18,5,4,3},
    {23,4,3,3},{27,3,2,4},{31,2,1,4},
  })
  frond(c,angle,-14,-1,48,-.4,{
    {6,3,2,1},{10,4,3,2},{15,5,4,2},{20,6,5,3},
    {26,5,5,4},{31,4,4,3},{36,4,3,4},{40,3,2,4},{43,2,1,4},
  })
  frond(c,angle,1,1.3,58,0,{
    {5,2,2,1},{9,3,4,2},{14,5,5,2},{19,6,5,3},
    {25,6,6,4},{31,6,5,3},{37,5,5,4},{42,4,4,4},
    {47,3,3,4},{51,2,2,4},{54,1,1,4},
  })
end
return s

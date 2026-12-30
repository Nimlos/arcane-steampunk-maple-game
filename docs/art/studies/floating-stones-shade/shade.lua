-- Cast shadow on the meadow. Each column spans the far and near edges.
local palette={table.unpack((require("palette")))}
for i,hex in ipairs({"#11638270","#0d628998","#095778ac","#08476ab8","#073b60c2"}) do
  palette[#palette+1]={"shade"..i,hex}
end
local s=px.sprite{w=426,h=42,palette=palette}
local c=s:cel("shade",1)
local contour={
  {0,24,24},{14,21,26},{46,18,27},{68,15,26},{71,15,31},
  {96,13,35},{132,11,36},{160,10,40},{204,6,39},{230,6,35},
  {271,2,33},{301,2,30},{320,4,27},{345,4,25},{355,5,21},
  {389,7,20},{406,9,17},{425,12,12}
}
local floor,sin=math.floor,math.sin
-- Grass tips make paired cuts through the front edge and points at the back.
local function edge(x)
  local t=(x*37+floor(x/7)*19)%53
  if t<6 then return -2 elseif t<16 then return -1 end
  if t>45 then return 1 end
  return 0
end
for i=2,#contour do
  local a,b=contour[i-1],contour[i]
  for x=a[1],b[1] do
    local f=(x-a[1])/(b[1]-a[1])
    local top=floor(a[2]*(1-f)+b[2]*f+.7*sin(x*.28)+.5)
    local base=floor(a[3]*(1-f)+b[3]*f+.8*sin(x*.37)+.5)
    for y=math.max(0,top-3),math.min(41,base+2) do
      local u=x+floor(y*.75)
      local d=math.min(y-top-edge(u),base-y+edge(u+25))
      if d>=0 then
        local ripple=sin(x*.07+y*.76)+.65*sin(x*.23+y*1.6)
        local depth=math.min(d, (x+5)/9, (432-x)/9)
        local v=1.6+depth*.32+ripple*.45
        c:px(x,y,"shade"..math.max(1,math.min(5,floor(v))))
      end
    end
  end
end
return s

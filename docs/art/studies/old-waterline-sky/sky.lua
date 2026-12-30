-- Old Waterline sky, static 640 x 180. First stars above a coral afterglow.
local palette={table.unpack((require("palette")))}
local dusk={
  "254caa","294fb0","2c52b4","3055b8","3459bb","395dbd","3d61bf",
  "4365c2","4969c5","506dc7","5871c8","6074ca","6a77cb","757acb",
  "817ecb","8d81cb","9985ca","a389c9","ae8dc7","b991c6","c494c4",
  "cf97c1","d99abd","e39db9","ec9fb4","f3a2af","f8a6ab","fcaca8",
  "ffb3a5","ffbba4","ffc4a5"
}
for i,hex in ipairs(dusk) do palette[#palette+1]={"dusk"..i,"#"..hex} end
palette[#palette+1]={"star","#fff1c8"}
palette[#palette+1]={"flare","#ffd89f"}
palette[#palette+1]={"ray","#e0b4b8"}
local s=px.sprite{w=640,h=180,palette=palette}
local c=s:layer("sky")
local floor,exp=math.floor,math.exp

-- Row, cool-edge shade and added warmth along the lake's reflected light.
local stops={
  {0,2.4,0},{25,4,0},{43,6,.25},{65,9,.7},{80,11,1.3},
  {96,14,2.2},{110,17,3.8},{119,19.5,6.2},{127,21.5,8},
  {134,21,5},{144,19,2},{160,16,1},{179,14,0}
}
-- Stagger the short strokes within longer ones so adjacent bands break
-- at different points. The breeze flattens the marks near the horizon.
local function marks(x,y,w,h)
  local i,j=floor((x+y*.9)/w),floor(y/h)
  local n=(i*173+j*7583)%65521
  return ((n*n*937)%65521)/32760-1
end
for k=2,#stops do
  local a,b=stops[k-1],stops[k]
  for y=a[1],b[1]-(k==#stops and 0 or 1) do
    local t=(y-a[1])/(b[1]-a[1])
    local shade=a[2]+t*(b[2]-a[2])
    local light=a[3]+t*(b[3]-a[3])
    for x=0,639 do
      local u=x*(1-.46*y/180)
      local drift=marks(u,y,11,4)*.43+marks(u+4,y+2,17,7)*.33
      local flecks=marks(u,y,4,3)*.51+marks(u+5,y+1,3,2)*.34
      local v=shade+light*exp(-((x-465)/185)^2)+drift+flecks
      c:px(x,y,"dusk"..math.max(1,math.min(#dusk,floor(v+.5))))
    end
  end
end

-- Two guides and a few much fainter points, leaving the crescent room.
local glint={r="ray",f="flare",s="star"}
c:grid(442,19,{"..r..","..f..","rfsfr","..f..","..r.."},glint)
c:grid(307,24,{".r.","fsf",".r."},glint)
c:grid(625,53,{".r.","rsr",".r."},glint)
for _,p in ipairs({{84,30,13},{188,28,15},{196,31,11},{241,14,12},
                   {356,43,14},{396,10,12},{553,9,20},{592,33,25}}) do
  c:px(p[1],p[2],"dusk"..p[3])
end
return s

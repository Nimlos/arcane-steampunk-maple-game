-- Storm Crowns. Snow cutting across the cliff in broken diagonal gusts.
local palette = {table.unpack((require("palette")))}
for i, hex in ipairs({"#bfccf23c","#d6e0ff71","#e5edffac","#f6f9ffdc","#fffef8"}) do
  palette[#palette+1] = {"snow"..i, hex}
end
local s = px.sprite{w=640,h=300,palette=palette}

-- Gust centres at peak brightness, peak frame (zero based), drift per step.
local gusts = {
  {80,42,11,13}, {440,74,0,15}, {537,202,2,12}, {206,131,3,14},
  {341,51,5,16}, {45,194,5,14}, {533,106,6,16}, {368,194,7,15},
  {163,69,7,17}, {622,32,8,14}, {255,216,9,13}, {20,129,10,12}
}
-- Offset, wake length and time lag. Short flecks tumble off the long strokes.
local flecks = {
  {-60,8,2,1}, {-31,-18,0,0}, {-22,3,5,-1}, {-14,12,1,1},
  {0,0,9,0}, {8,-16,1,1}, {22,-26,4,0}, {31,8,0,-1},
  {58,-7,2,0}, {85,20,0,1}, {-74,-30,1,-1}
}
local strength = {5,5,4,3,2,1,0}
for f=1,12 do
  if f>1 then s:dup_frame(1) end
  s:duration(f,200)
  local c=s:cel("snow",f):clear()
  for i,g in ipairs(gusts) do
    for j,d in ipairs(flecks) do
      local t=(f-1-g[3]-d[4]+6)%12-6
      local light=strength[math.abs(t)+1]
      local dx=g[4]-(i+j)%4
      local dy=math.floor(dx*.72+.5)
      local x=g[1]+d[1]+t*dx
      local y=g[2]+d[2]+t*dy+(i*j%13)-6
      if y>215 then light=light-math.floor((y-215)/16) end
      if (j+i)%3==0 then light=light-1 end
      if light>0 then
        local function dot(a,b,v)
          if a>=0 and a<640 and b>=0 and b<300 then c:px(a,b,"snow"..v) end
        end
        local wake=math.floor(d[3]*(.4+light*.12))
        for k=0,wake do
          dot(x-k,y-math.floor(k*dy/dx+.5),math.max(1,light-math.ceil(k*.45)))
        end
        if light>=4 and (i+j)%2==0 then dot(x-1,y,light-1) end
      end
    end
  end
end
s:tag("Loop",1,12)
return s

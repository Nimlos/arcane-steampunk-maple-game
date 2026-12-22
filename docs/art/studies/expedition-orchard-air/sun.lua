-- A study-local wash of light from the morning sky's sun, behind the
-- playable bank. Reuse the upper-left daylight tint with stepped coverage.
local p={table.unpack((require("palette")))}
for i=1,12 do
  p[#p+1]={"light"..i,string.format("#fff5cf%02x",i*4)}
end
local s=px.sprite{w=640,h=256,palette=p}
local c=s:cel("sun",1)
local bands={{-41,14,4},{-20,6,6},{-10,2,7},{4,11,11},{21,4,8},{48,4,7},{67,17,5}}
for y=32,255 do
  local depth=y-31
  local spread=depth/110
  for _,beam in ipairs(bands) do
    local mid=179+depth*.45+beam[1]*spread
    local w=beam[2]*spread
    for x=math.ceil(mid-w),math.floor(mid+w) do
      local a=math.floor(.5+beam[3]*(1-math.abs(mid-x)/w)^.42*(1-depth/224)^.72)
      if a>0 then c:px(x,y,"light"..a) end
    end
  end
end
return s

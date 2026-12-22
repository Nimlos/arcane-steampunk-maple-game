-- Surface light weaving around the piles beneath the reflected bow.
local p={table.unpack((require("palette")))}
for _,v in ipairs({{"aura","#8146ff44"},{"wash","#a96cff77"},{"flow","#c489ffaa"},
                   {"light","#f1b3ffbb"},{"glint","#fff7ffff"}}) do p[#p+1]=v end
local s=px.sprite{w=640,h=360,palette=p}
local c=s:layer("current")
local path=require("arcane.curves").contour({
  {{628,146},{648,176},{463,183},{509,203}},
  {{509,203},{580,231},{342,217},{331,248}},
  {{331,248},{323,272},{451,268},{325,289}},
  {{325,289},{151,320},{-3,275},{-45,305}}
},220)
require("arcane.lighting").glow(c,path,{{9,"aura"},{6,"wash"},{4,"flow"},{1,"light"}})
for i,v in ipairs(path) do
  local x,y=v[1],v[2]
  if i%7==0 then c:fill(x,y+math.floor(5*math.sin(i*.05)),2+i%6,1,"light") end
  if i%23==1 then
    c:line(x-2,y,x+2,y,"glint")
    c:line(x,y-1,x,y+1,"glint")
  end
end
s:tag("PierCurrent",1,1)
s:duration(1,1000)
return s

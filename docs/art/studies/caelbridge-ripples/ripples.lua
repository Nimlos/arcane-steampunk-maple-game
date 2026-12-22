-- Broken glints on the lake at the Koi ferry terminal.
-- The plate follows the viaduct at 25% scroll, starting at its row 212.
local p = {table.unpack((require("palette")))}
for _,v in ipairs({
  {"foam","#83e2e4bb"}, {"spray","#b0ecf5de"}, {"glint","#fff7da"},
  {"sun","#ffdd94ef"}, {"cool","#dbfffcf0"}, {"shade","#386f9c99"}
}) do p[#p+1] = v end
local s = px.sprite{w=720,h=128,frames=32,palette=p}
-- Centre x, row, phase, half-width, crest duration. Leave the low arches,
-- tethered islands and the purple current along the far bank undisturbed.
local swells = {
  {94,23,2,4,14},{111,29,6,6,17},{123,42,18,4,12},
  {86,58,27,6,15},{104,64,23,8,19},{113,71,29,4,13},
  {69,78,15,7,18},{54,92,18,4,12},{122,110,11,8,18},
  {148,123,7,7,14},{184,87,9,5,14},{204,76,6,7,19},
  {172,99,19,9,17},{179,104,23,5,15},{228,94,0,6,15},
  {220,119,24,7,18},{239,115,22,4,13},{294,109,3,11,20},
  {583,119,4,7,18},{626,113,17,9,20},{643,106,13,6,13},
  {656,118,28,5,16},{667,103,7,7,16},{683,96,23,9,17},
  {695,91,20,5,13},{699,64,29,8,18},{704,73,4,4,13},
  {683,83,10,5,12},{711,52,15,4,16},{712,106,27,5,17},
}
local function round(x) return math.floor(x+.5) end
for f=0,31 do
  local c=s:cel("ripples",f+1)
  for _,v in ipairs(swells) do
    local x,y,start,r,span=table.unpack(v)
    local t=(f-start)%32/span
    if t<1 then
      local light=math.sin(math.pi*t)^2
      local w=round(light*r)
      local warm=math.abs(x-108)<25
      local u=x+round((t-.5)*8)
      if w>0 then
        c:line(u-w,y,u+w,y,warm and "sun" or "foam")
        if w>2 then
          c:line(u-w+1,y+1,u-1,y+1,"shade")
          c:line(u-w//2,y,u+w//2,y,warm and "glint" or "spray")
        end
        if light>.78 then
          c:px(u+w+2,y,"foam")
          c:px(u-1,y,warm and "glint" or "cool")
          if light>.93 and r>=6 then
            c:line(u-1,y-1,u-1,y+1,warm and "glint" or "cool")
          end
        end
      end
    end
  end
  s:duration(f+1,100)
end
s:tag("Ripples",1,32)
return s

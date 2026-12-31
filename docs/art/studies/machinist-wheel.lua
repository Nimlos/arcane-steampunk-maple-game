-- Trade Places. Three brass plates surround a suspended spindle, as in
-- the Floating plates study. Both loops use the same (16,16) pivot.
local palette = require("palette")
for _,swatch in ipairs({
  {"gold","#ffaf16"}, {"sun","#ffdd8a"}, {"milk","#fff1ce"},
  {"deep","#4b107e"}, {"aether","#942bff"}, {"lilac","#ac88ff"},
  {"glint","#ffd2ff"},
}) do palette[#palette+1] = swatch end
local s = px.sprite{w=32, h=32, palette=palette}
s:tag("Spin", 1, 8)
s:tag("Hover", 9, 16)

-- One third of a turn loops. Light stays fixed as the radial bevels turn.
local pitch = 2*math.pi/3
local function spin(c,k)
  for y=-13,13 do
    for x=-13,13 do
      local radius = math.sqrt(x*x+y*y)
      local angle = math.atan(y,x) + math.pi/2 - k*pitch/8
      local offset = (angle+pitch/2)%pitch-pitch/2
      if radius>=9.6 and radius<13.45 and math.abs(offset)<0.73 then
        local light = -x-y
        local t = light>8 and "gold" or light>-7 and "brass" or "brass_d"
        if radius>12.4 then
          t = light>9 and "milk" or light>0 and "sun" or "brass_d"
        elseif radius<10.6 then
          t = light>0 and "brass_d" or "brass_l"
        elseif math.abs(offset)>0.62 then
          t = offset*(x-y)>0 and "sun" or "brass_d"
        end
        c:px(16+x,16+y,t)
      end
    end
  end
  c:outline("outline")
end

local key = {
  i="outline", b="brass_d", g="brass", a="gold", s="sun", w="milk",
  p="deep", v="aether", l="lilac", u="glint",
}
-- The crown rises first. Each flank follows with a slight delay.
local lift = {0,0,1,1,1,1,0,0}
local function hover(c,k)
  c:grid(10,8-lift[k+1],{
    "...iiiiiii...", ".iiwwsssagai.", "isaggggggggbi",
    ".igiiiiiiibi.", "..i.......i..",
  },key)
  c:grid(7,13+lift[(k-1)%8+1],{
    ".ii.....", "iwsi....", "isgi....", "iagi....",
    "iabi....", "igbi....", ".igbi...", ".isagi..",
    "..isagi.", "...igabi", "....ibi.", ".....i..",
  },key)
  c:grid(18,13+lift[(k-2)%8+1],{
    ".....ii.", "....isai", "....igbi", "....igbi",
    "....igbi", "....igbi", "...isbi.", "..isgbi.",
    ".isgbi..", "isgbi...", ".ibi....", "..i.....",
  },key)
end

local function spindle(c,k,small)
  if small then
    c:grid(13,13,{
      "..iii..", ".isagi.", "iwulppi", "ilvvvli",
      "ivppppi", ".iagbi.", "..iii..",
    },key)
    if k==3 or k==4 then c:px(15,16,"glint") end
  else
    c:grid(11,10,{
      "....iii....", "...isagi...", "..iwsaabi..",
      "..iaaggbi..", ".illlppppi.", "iwullppplvi",
      "iullvvvvvpi", "ivvvpppppvi", ".ivpppppvi.",
      "..isgggbi..", "..igggbbi..", "...igbbi...", "....iii....",
    },key)
    if k>=2 and k<=5 then c:line(14,16,16,16,"lilac") end
  end
end

for f=1,16 do
  local k = (f-1)%8
  local small = f>8
  local c = s:cel("plates",f)
  if small then hover(c,k) else spin(c,k) end
  spindle(s:cel("glass",f),k,small)
  s:duration(f, small and 100 or (k%3==1 and 34 or 33))
end
return s

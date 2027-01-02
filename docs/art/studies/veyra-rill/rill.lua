-- Veyra. Broken threads of sunlight over the cataracts, 16 × 28, side on.
-- Visual target: veyra-v3
local palette = {table.unpack((require("palette")))}
local ease = require("arcane.motion").ease
local function round(n) return math.floor(n+.5) end

-- The same three lights as the painted river, fading back into the spray.
local water = {}
for i,hex in ipairs({"aff5fe","dbfeff","fffffc"}) do
  water[i] = {}
  for k=1,12 do
    local name = "foam"..i.."_"..k
    palette[#palette+1] = {name,"#"..hex..string.format("%02x",round(k*255/12))}
    water[i][k] = name
  end
end

local s = px.sprite{w=16,h=28,frames=16,palette=palette}
s:duration(100)
s:tag("Rill",1,16)

-- Column, first frame (from zero), time to fall, first row and length.
-- Narrow rivulets flicker between the longer, brighter ribbons.
local streams = {
  { 4, 0,10,1,7}, {11, 3, 8,4,5}, { 6, 5,11,2,4},
  {13, 7,10,1,6}, { 2, 9, 9,5,4}, { 8,11, 9,1,7},
  {10,14,12,3,4},
}
-- Chips of spray leaving a thread. Column, row, birth, drift and lifespan.
local spray = {
  { 3, 6, 2,-2,7}, {12,10, 5, 2,6}, { 5, 9, 9,-2,6},
  {12, 4, 9,-1,7}, { 3,11,12, 2,6}, { 9, 7,14, 2,7},
  { 9,10, 3,-2,6},
}
for f=0,15 do
  local c = s:cel("Sun on the falls",f+1)
  local function dab(x,y,light,alpha)
    if y<1 or y>26 then return end
    local k = round(12*alpha*ease(y/4)*ease((27-y)/5))
    if k>0 then c:px(x,y,water[light][k]) end
  end
  for _,q in ipairs(streams) do
    local x,start,life,top,length = table.unpack(q)
    local t = (f-start)%16/life
    local y = top+round((28-top)*t*(.68+.32*t))
    local n = round(length*(.55+.65*t))
    -- Let the tail follow the glint into the mist, even after it passes y27.
    if y-n<=26 then
      local a = ease((t+.1)*3)*(length>=5 and 1 or .73)
      -- A sunlit left edge. The thin tail tears away from the head.
      for j=0,n do
        if j~=n-1 or n<5 then
          if j==1 then dab(x,y-1,3,a)
          else dab(x,y-j,2,a*(1-.82*j/n)) end
        end
      end
      if length>=5 then
        dab(x+1,y-1,1,a*.54)
        dab(x+1,y,1,a*.27)
        if t>.35 then dab(x,y+2+round(t*t),3,a*.85) end
      end
    end
  end
  for _,q in ipairs(spray) do
    local x,y,start,drift,life = table.unpack(q)
    local t = (f-start)%16/life
    if t<1 then
      dab(x+round(drift*t),y+round(t*(8+5*t)),3,.84*ease(4*t)*ease(4-4*t))
    end
  end
end
return s

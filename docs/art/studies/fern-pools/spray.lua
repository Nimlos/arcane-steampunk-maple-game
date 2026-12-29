-- Fern Pools, 90 x 48. Beads rise from the broad spill's impact at (45,44).
local p = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"glint","#FAFFFF"}, {"bead","#A0EEFF"}, {"tint","#50BAE4CA"},
}) do p[#p+1] = colour end
local s = px.sprite{w=90,h=48,frames=1,palette=p}
local function round(v) return math.floor(v+.5) end

-- Launch time, lateral speed, lift and size. The last shallow kicks
-- clear the collapsing foam just as the first high drops fall back.
local drops = {
  {0.0, -6.0, 20, 3}, {0.1,  7.3, 17, 1}, {0.2,  4.0, 21, 2},
  {0.4, -9.1, 15, 2}, {0.6, -5.8, 18, 1}, {0.8,  8.5, 16, 3},
  {1.1,  4.9, 18, 1}, {1.3, -3.4, 21, 2}, {1.5, -7.2, 18, 1},
  {1.9,  6.7, 18, 2}, {2.1, -8.0, 15, 3}, {2.6,  9.2, 14, 1},
  {2.8, -4.7, 14, 1}, {3.0,  4.2, 15, 2},
}

for f=1,12 do
  if f>1 then s:dup_frame(1) end
  s:duration(f,200)
  local c=s:cel("spray",f):clear()
  for _, drop in ipairs(drops) do
    local start,dx,lift,size=table.unpack(drop)
    local t=f-start
    local height=t*(lift-3.5*t)
    if height>0 then
      local x,y=45+round(dx*t),44-round(height)
      c:px(x,y,size==1 and "bead" or "glint")
      if size>=2 then c:px(x,y+1,"bead") end
      if size==3 then c:px(x+1,y+1,"tint") end
    end
  end
end
return s

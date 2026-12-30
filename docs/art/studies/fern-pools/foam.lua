-- Fern Pools, 76 x 25. The spill strikes at (38,19). Separate spray and rings.
-- Adapt the Hollow Sluice plume's mist and sunlit curls to a short impact.
local p = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"haze","#86DAFF53"}, {"veil","#9AE8FA99"}, {"blue","#50BAE4CA"},
  {"ice","#A0EEFF"}, {"froth","#D6FBFF"}, {"flash","#FAFFFF"},
}) do p[#p+1] = colour end
local s = px.sprite{w=76,h=25,frames=1,palette=p}
local function round(v) return math.floor(v+.5) end

-- Each jet bends outwards and rolls over at its tip. Overlap the wakes
-- below the curls so gaps of open air remain between the higher crests.
local function jet(c,side,root,reach,rise,turn)
  for n=0,24 do
    local u=n/24
    local x=38+side*round(root+reach*u)
    local y=19-round(rise*u*(2-u)-turn*u^6)
    local r=round((1-u)^2*3+1)
    c:ellipse(x,y,r+2,r+1,"haze",true)
  end
  for n=0,24 do
    local u=n/24
    local x=38+side*round(root+reach*u)
    local y=19-round(rise*u*(2-u)-turn*u^6)
    local r=round((1-u)^2*3)
    c:ellipse(x,y,r+1,r+1,"veil",true)
    c:ellipse(x,y,r+1,r,"ice",true)
    c:px(x,y-r,"flash")
    if n==20 then c:fill(x-1,y-1,2,1,"flash") end
  end
end

local function crest(c,x,y,r,h,light)
  c:ellipse(x,y,r+1,h,"blue",true)
  c:ellipse(x-1,y-1,r,h,"ice",true)
  c:ellipse(x-1,y-1,r-1,h-1,"froth",true)
  c:fill(x-r,y-h,r,1,light)
  c:fill(x-2,y-h-1,3,1,light)
end

for f=1,12 do
  if f>1 then s:dup_frame(1) end
  s:duration(f,200)
  local c=s:cel("foam",f):clear()
  if f<=4 then
    local width=({18,23,26,27})[f]
    c:ellipse(38,20,width,2,"veil",true)
    jet(c,-1,7,width-6,({8,9,6,4})[f],1)
    jet(c, 1,8,width-6,({6,8,9,5})[f],1)
    jet(c,-1,4,8+f,({11,14,10,5})[f],2)
    jet(c, 1,5,7+f,({13,11,14,7})[f],2)
    jet(c, 1,0,4,({7,10,8,4})[f],1)
    local h=({4,5,4,2})[f]
    crest(c,42+f,19,6,h,"flash")
    crest(c,34-f,19,5,h-1,"flash")
    crest(c,38,20,6,h-1,"flash")
    for _,side in ipairs({-1,1}) do
      crest(c,38+side*(10+f),20,4,2,"flash")
      crest(c,38+side*(13+2*f),20,3,1,"froth")
    end
    c:fill(32-f,20,11,1,"flash")
    c:fill(40+f,21,6,1,"froth")
  elseif f==5 then
    c:ellipse(38,20,19,1,"veil",true)
    crest(c,29,20,4,1,"froth")
    crest(c,45,19,5,2,"froth")
    c:fill(32,19,7,1,"ice")
  elseif f==6 then
    c:fill(22,20,7,1,"veil")
    c:fill(42,19,6,1,"veil")
    c:fill(50,19,4,1,"ice")
  end
end
return s

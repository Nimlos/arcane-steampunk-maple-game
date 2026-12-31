-- Bubble Glass, right-facing around (32,32) at 24 px above the boots.
-- The folded brass fan catches the blow on its outer pane. Clear centre
-- for the wearer, open palm, and front claw over the lip of the fan.
local palette = require("palette")
for _,swatch in ipairs({
  {"ink","#163453"}, {"edge","#1c537cbe"}, {"shade","#14748692"},
  {"pool","#31cdbb5c"}, {"glass","#86f8dc65"}, {"foam","#d6fff5a8"},
  {"jade","#70ffdd"}, {"white","#ffffef"}, {"gold","#ffb142"},
  {"sun","#ffe892"}, {"bronze","#974a28"}, {"ghost","#c6fff289"},
}) do palette[#palette+1]=swatch end
local s=px.sprite{w=64,h=64,palette=palette}
s:tag("Bubble",1,4)
s:tag("Absorb",5,8)

-- Thick green glass at glancing angles, with a second reflected rim.
local function globe(c,f)
  for y=4,60 do
    for x=4,60 do
      local u,v=x-32,y-32
      local r=math.sqrt(u*u+v*v)
      local t
      if r<=28.5 then
        if r>=27.5 then t="ink"
        elseif r>=26.5 then t=u+v>21 and "rune" or "jade"
        elseif r>=25 then t=u+v>21 and "shade" or "foam"
        elseif r>=22 then t="pool"
        elseif r>=19 and u+v < -14 then t="glass" end
      end
      if t then c:px(x,y,t) end
    end
  end
  -- Fan panes are cut across the changing light, with one dark facet
  -- turned under the front shoe of the hinge.
  c:poly({{40,7},{49,12},{55,19},{57,25},{47,45},{42,39}},"glass")
  c:poly({{58,24},{59,34},{56,45},{49,52},{45,45}},"shade")
  c:poly({{43,45},{58,34},{56,40},{46,47}},"foam")
  c:poly({{9,36},{12,43},{22,53},{15,50},{10,44}},"glass")
  local n=({0,1,2,1,1})[f]
  c:poly({{9+n,25-n},{11+n,18-n},{18+n,11-n},{25+n,9-n},
          {20+n,13-n},{13+n,19-n}},"white")
  c:line(10,28,10,30,"white")
  c:line(14+n,23,17+n,20,"foam")
  c:line(31,6,37,6,"white")
  c:line(21,56,28,58,"jade")
  c:line(49,31-n,54,24-n,"white")
  c:line(54,24-n,54,21-n,"white")
  c:line(54,41,53,43,"rune_l")
end

local function fan(c)
  -- A single eccentric mounting keeps the face and casting hand clear.
  c:poly({{37,58},{43,46},{55,19},{57,20},{47,47},{41,58}},"bronze")
  c:line(39,56,55,20,"gold")
  c:line(47,37,53,23,"sun")
  c:line(45,46,57,43,"bronze")
  c:line(45,45,57,42,"gold")
  c:line(46,45,51,44,"sun")
  c:line(45,46,49,53,"bronze")
  c:line(46,46,50,53,"gold")
  for _,p in ipairs({{55,19},{57,43},{49,53},{39,58},{45,46}}) do
    local x,y=table.unpack(p)
    local big=x==45
    c:circle(x,y,big and 3 or 2,"bronze",true)
    c:circle(x,y,big and 2 or 1,"gold",true)
    c:line(x-1,y-1,x,y-1,"sun")
    c:px(x,y,big and "outline" or "white")
  end
  c:outline("outline")
end

local function gleam(c,x,y,n)
  c:line(x-n,y,x+n,y,"white")
  c:line(x,y-n-1,x,y+n+1,"white")
  if n>1 then c:rect(x-1,y-1,3,3,"white") end
end

for f=1,5 do
  globe(s:cel("pane",f),f)
  fan(s:cel("ribs",f))
  local c=s:cel("shine",f)
  if f<=4 then
    gleam(c,16,12,({1,3,2,0})[f])
    if f>2 then gleam(c,57,35,f-2) end
    s:duration(f,100)
  else
    c:poly({{45,22},{53,28},{56,15},{57,29},{62,25},{58,33},
            {62,39},{56,37},{53,48},{52,37},{41,39},{51,33}},"jade")
    c:path({{54,33},{40,26},{43,22},{37,14}},"white")
    c:path({{54,33},{45,35},{41,46},{34,49}},"white")
    c:path({{54,33},{56,21},{50,10}},"white")
    gleam(c,54,33,6)
    s:duration(f,50)
  end
end

-- Travel in three directions away from the contact. Leave the edges of
-- the wrist clear again as the small reflections wink out.
for f=6,8 do
  local c=s:cel("fragments",f)
  local age=f-6
  local function shard(x,y,dx,dy)
    x,y=x+age*dx,y+age*dy
    local r=3-age
    c:poly({{x-r,y+r},{x-r,y},{x+r,y-2*r},{x,y+r}},age==0 and "jade" or "ghost")
    c:line(x-r,y,x+r,y-2*r,age==2 and "ghost" or "white")
  end
  shard(47,17,-2,-3)
  shard(56,24,1,-5)
  shard(43,38,-3,3)
  shard(55,44,2,4)
  shard(36,16,-4,-4)
  shard(45,54,-3,2)
  if f==6 then
    c:path({{9,45},{5,34},{7,20},{16,11},{21,9}},"jade")
    c:line(14,48,20,54,"foam")
    gleam(c,54,33,3)
  end
  s:duration(f,50)
end
return s

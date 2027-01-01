-- Fog Window. The axis falls one pixel every five towards the eyepiece.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"pitch", "#372333"}, {"umber", "#64362f"}, {"oxide", "#935033"},
  {"bronze", "#bc6e35"}, {"amber", "#e59642"}, {"gold", "#ffcb68"},
  {"light", "#ffe4a0"}, {"sun", "#fff8d8"}, {"oak", "#b77450"},
  {"grain", "#dc9960"}, {"deep", "#213051"}, {"glass", "#26577c"},
  {"blue", "#3499bb"}, {"sky", "#72dce2"}
}) do palette[#palette+1] = colour end
local s = px.sprite{w=139,h=97,palette=palette}
local c = s:layer("lookout telescope")
local round = function(x) return math.floor(x+.5) end
local ink = "outline"

local function collar(x,y,r,h)
  c:fill(x-r,y,2*r+1,h,ink)
  for i=-r+1,r-1 do
    local tone = i<-.7*r and "amber" or i<-.35*r and "light" or
      i<.15*r and "bronze" or i<.72*r and "umber" or "oxide"
    c:line(x+i,y+1,x+i,y+h-2,tone)
  end
  c:line(x-r+1,y+1,x+1,y+1,"gold")
  c:px(x-round(.55*r),y+1,"sun")
  c:line(x+1,y+h-2,x+r-1,y+h-2,"pitch")
end

-- Oak struts, pegged spreader and brass shoes.
c:fill(46,83,75,5,ink)
c:fill(46,84,75,1,"amber")
c:fill(46,85,75,2,"umber")
for _,dir in ipairs({1,-1,0}) do
  local grain = dir==1 and {ink,"oak","leather_l","leather","umber","pitch","leather","pitch",ink}
    or {ink,"grain","oak","oak","leather","umber","pitch","leather",ink}
  local function at(y) return 83+dir*round(11+(y-55)*.76) end
  for y=55,94 do
    for i,tone in ipairs(grain) do
      if y<63 and i>1 and i<9 then tone="pitch"
      elseif i==3 and (y+dir*6)%20<8 then tone="leather_l" end
      c:px(at(y)+i-5,y,tone)
    end
  end
  collar(at(61),59,5,6)
  collar(at(85),82,5,7)
  c:fill(at(85),84,3,3,"pitch")
  c:px(at(85)+1,85,"gold")
  collar(at(93),92,5,4)
end
collar(83,42,7,13)
collar(83,46,9,5)
collar(83,51,13,9)
collar(83,55,17,5)
for x=72,94,11 do
  c:fill(x,56,2,2,"umber")
  c:px(x,56,"light")
end

-- Turned sections. Each row starts on the curved end of the cylinder.
local function tube(a,b,r,band)
  for v=-r,r do
    local t=v/r
    local curl=round(.29*r*math.sqrt(1-.94*t*t))
    local x=round(14-v*.2)-curl+a
    local tone = t<-.82 and "gold" or t<-.69 and "amber" or
      t<-.52 and "light" or t<-.33 and "gold" or t<-.18 and "amber" or
      t<.1 and "bronze" or t<.3 and "oxide" or t<.6 and "umber" or
      t<.81 and "oxide" or "pitch"
    for i=0,b-a do
      local color=tone
      if i==0 or i==b-a or math.abs(v)==r then color=ink
      elseif i==b-a-1 then color="pitch"
      elseif i==1 and t<.35 then color="gold"
      elseif band and t<-.4 and t>-.7 then color="sun"
      elseif not band and t<-.48 and t>-.63 and i<.6*(b-a) then color="sun"
      elseif not band and i<4 and t>-.3 then color="umber"
      elseif band and t>.45 and t<.8 then color="amber" end
      c:px(x+i,18+round((x+i-14)/5)+v,color)
    end
  end
end
tube(88,111,5)
tube(105,112,8,true)
tube(71,97,9)
tube(89,94,11,true)
tube(39,87,12)
tube(81,88,14,true)
tube(5,48,14)
tube(40,47,16,true)
tube(0,12,17,true)

-- Recessed objective and the reflection of the bay.
for v=-17,17 do
  for u=-7,7 do
    local d=(u/6.5)^2+(v/17)^2
    if d<=1 then
      local x=round(14+u-v*.2)
      local y=18+v
      local color=d>.77 and ink or d>.59 and (u<0 and "gold" or "bronze")
        or d>.44 and "pitch" or v< -6 and "glass" or v< -1 and "sky"
        or v<3 and "blue" or v<7 and "glass" or "deep"
      c:px(x,y,color)
    end
  end
end
c:line(13,16,16,12,"sun")
c:line(13,17,15,15,"rune_l")
c:line(11,23,14,23,"blue")

local function stud(x,y,r)
  c:circle(x,y,r,ink,true)
  c:circle(x,y,r-1,"oxide",true)
  c:circle(x-1,y-1,r-2,"gold",true)
  c:circle(x,y,r-3,"pitch",true)
  c:px(x-1,y-1,"light")
end
collar(83,36,6,10)
stud(83,34,9)
stud(83,34,5)
c:line(81,36,85,32,"iron")
c:line(81,35,84,32,"light")

-- Fine adjustment wheel on a threaded stem.
c:line(90,47,112,54,ink)
for j=1,4 do c:line(90,47+j,112,54+j,j==1 and "amber" or j==4 and ink or "umber") end
for i=0,2 do
  local a=i*math.pi*2/3-.75
  local x,y=112+round(9*math.cos(a)),54+round(9*math.sin(a))
  for j=-1,1 do
    c:line(112+j,54, x+j,y,"pitch")
  end
  c:line(112,54,x,y,"amber")
end
for y=-10,10 do
  for x=-10,10 do
    local d=x*x+y*y
    if d>=44 and d<=106 then
      local color=(d<55 or d>88) and ink or x+y< -5 and "gold"
        or x+y<3 and "bronze" or "oxide"
      c:px(112+x,54+y,color)
    end
  end
end
stud(112,54,4)
return s

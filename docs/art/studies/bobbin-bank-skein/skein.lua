-- Bobbin Bank. A portable drying rack feeding the shuttle, at (0,129).
-- Use the shuttle study's oak and silk colours for the two halves of the tool.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"pitch", "#30202a"}, {"bark", "#5a3733"}, {"oak", "#c28a57"},
  {"cut", "#e7b373"}, {"sap", "#ffdd9c"}, {"oxide", "#68312c"},
  {"amber", "#b86418"}, {"honey", "#e68c14"}, {"silk", "#ffb526"},
  {"gold", "#ffdb54"}, {"lemon", "#ffec84"}, {"sun", "#fff4c2"}
}) do palette[#palette+1] = colour end

local s = px.sprite{w=152, h=112, palette=palette}
local curves = require("arcane.curves")
local round = function(n) return math.floor(n+.5) end
local rack = s:layer("split oak")
local light = {"outline","cut","oak","leather_l","leather","bark","outline"}
local shade = {"outline","leather_l","leather","bark","pitch","outline"}

-- Lay split poles across each other, keeping the bright sapwood on the left.
local function pole(x,y,foot,ramp)
  for j=y,110 do
    local mid = x+round((foot-x)*(j-y)/(110-y))
    for k,col in ipairs(ramp) do
      if j==y or j==110 then col="outline"
      elseif j==y+1 then col = k<=3 and "sap" or "oak"
      elseif j>19 and j<26 and k==2 then col="leather"
      elseif k==3 and (j+x)%26<9 then col="leather_l"
      elseif k==4 and (j-x)%31<12 then col="leather" end
      rack:px(mid+k-4,j,col)
    end
  end
end
pole(19,6,4,shade)
pole(91,9,71,shade)
for i,col in ipairs(shade) do
  rack:line(10,51+i,25,57+i,col)
  rack:line(82,53+i,98,57+i,col)
end
pole(13,2,35,light)
pole(85,6,106,light)
for i,col in ipairs(light) do
  rack:line(4,11+i,101,17+i,col)
end
rack:line(5,13,11,13,"sap")
rack:line(26,14,39,15,"sap")
rack:line(54,16,63,17,"cut")
rack:line(5,16,10,16,"leather_l")
rack:ellipse(4,15,2,3,"outline",true)
rack:ellipse(4,15,1,2,"leather_l",true)
rack:line(4,13,5,14,"cut")
rack:line(101,18,101,24,"outline")

local function lash(x,y)
  for i=-4,2,3 do
    for j,col in ipairs({"pitch","cut","leather"}) do
      local a = x+i+j
      rack:path({{a-1,y-5},{a+1,y-1},{a+1,y+2},{a,y+5}},col,false)
    end
  end
  for i,col in ipairs({"pitch","sap","oak","pitch"}) do
    rack:line(x-6,y+2+i,x+6,y-6+i,col)
  end
  rack:line(x+2,y-2,x+5,y-4,"cut")
end
lash(15,16)
lash(88,20)

-- One long loop hangs between two turns. Layer individual fibres around
-- the bend so the inside of the fold stays open at gameplay size.
local loop = s:layer("looped skein")
loop:poly(curves.contour({
  {{29,18},{29,38},{31,75},{41,75}},
  {{41,75},{52,75},{53,38},{53,18}},
  {{47,18},{47,36},{47,63},{41,63}},
  {{41,63},{36,63},{35,36},{35,18}}
}),"honey")
local fibres = {"oxide","amber","honey","silk","gold","honey",
                "silk","lemon","gold","silk","honey","amber","oxide"}
for i,col in ipairs(fibres) do
  local a,b = 26+i*.74,55-i*.68
  local y = 77-i*1.15
  local bow = curves.contour({
    {{a,16},{a+1,36},{a+2,y},{41,y}},
    {{41,y},{b-1,y},{b,36},{b,17}}
  })
  loop:path(bow,col,false)
end

-- Two shorter fringes catch on the rail, swept to the left by the wind.
local function fringe(x,y,length)
  local tip = y+length-6
  loop:poly(curves.contour({
    {{x+2,y},{x+2,y+17},{x,tip-3},{x-4,tip}},
    {{x+5,tip},{x+6,tip-3},{x+8,y+17},{x+8,y}}
  }),"honey")
  for i,col in ipairs({"oxide","amber","silk","lemon","gold","honey","silk","amber","oxide"}) do
    local u = x+i
    local drop = y+length+({-3,0,-1,1,-2,0,-4,-1,-3})[i]
    local tail = u-8+round(i*.5)
    loop:path(curves.cubic({u,y},{u,y+17},{u-2,drop-8},{tail,drop}),col,false)
  end
end
fringe(61,18,55)
fringe(72,19,57)
local function wrap(x,y)
  for i,col in ipairs({"oxide","honey","lemon","gold","silk","honey","gold","amber","oxide"}) do
    local u = x+i
    loop:path({{u-2,y},{u,y+3},{u,y+7}},col,false)
  end
  loop:line(x,y,x+6,y,"oxide")
  loop:line(x+1,y+1,x+5,y+1,"sun")
  loop:line(x+2,y+2,x+3,y+3,"lemon")
end
wrap(27,12)
wrap(46,13)
wrap(61,14)
wrap(72,15)

-- The free strand crosses the fringes and the near lip of the eye.
-- Sample once per column to keep the fine highlight unbroken.
local thread = s:layer("running silk")
for x=52,150 do
  local t = (x-52)/98
  local y = round(39+99*t-83*t*t)
  thread:px(x,y,(x<84 or x>133) and "lemon" or "sun")
  thread:px(x,y+1,"honey")
  thread:px(x,y+2,"oxide")
end
return s

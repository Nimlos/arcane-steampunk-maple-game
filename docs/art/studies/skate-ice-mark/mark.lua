-- Night Skate. Repeat at y232, with the Traveller's soles just above row 24.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"plane","#72d9ff1e"}, {"deep","#003b8927"}, {"vein","#60c3fc49"},
  {"facet","#98ecff77"}, {"mist","#62e5ff45"}, {"wake","#57baff90"},
  {"groove","#03377488"}, {"cut","#074481c0"}, {"glaze","#218cccbb"},
  {"blue","#53caff"}, {"glass","#95ebff"}, {"snow","#ccf4ff"},
  {"white","#f3ffff"}, {"dust","#c3f5ffaf"}
}) do palette[#palette+1]=colour end
local w=640
local s=px.sprite{w=w,h=128,palette=palette}
local c=s:layer("lake glass")
local sin,cos,floor=math.sin,math.cos,math.floor

-- Long bevels beneath the glass. The facets transmit the sky's reflection.
-- Each ridge runs from the broad end of a plane to its narrow tip.
local function bevel(depth,points)
  for i=2,#points do
    local x,y=table.unpack(points[i-1])
    local u,v=table.unpack(points[i])
    for a=x,u-1 do
      local t=(a-x)/(u-x)
      local b=floor(y+(v-y)*t+.5)
      local size=floor(depth*(1-(a-points[1][1])/(points[#points][1]-points[1][1])))
      local glint=sin(.047*a)+.4*sin(.23*a)
      for j=-size,math.min(4,size),1 do
        if b+j<128 then
          local col=j<0 and "plane" or "deep"
          if j==0 then col=glint>.66 and "facet" or "vein" end
          c:px(a%w,b+j,col)
        end
      end
    end
  end
end
bevel(20,{{-110,160},{-89,137},{-56,108},{-20,91},{14,79},{46,71},{94,53}})
bevel(14,{{-122,147},{-29,113},{26,102},{70,91},{124,60}})
bevel(24,{{11,158},{32,141},{78,105},{99,92},{143,68}})
bevel(18,{{-30,168},{63,133},{155,99},{239,80},{353,50}})
bevel(22,{{161,155},{209,130},{261,107},{330,90},{430,60}})
bevel(12,{{258,154},{274,131},{304,94},{333,77},{370,68}})
bevel(18,{{350,161},{385,137},{422,111},{489,95},{520,87},{615,51}})
bevel(11,{{415,160},{438,131},{460,105},{478,77},{494,66}})

-- The level contact edge catches light in narrow streaks. Both scratches
-- turn beneath it together, with an extra pixel of spread in the near turn.
for x=0,w-1 do
  local t=2*math.pi*x/w
  local gleam=sin(9*t)+.64*cos(21*t)+.3*sin(47*t)
  if gleam>.4 then c:px(x,23,"mist") end
  c:px(x,24,gleam>.86 and "white" or gleam>-.48 and "snow" or "glass")
  c:px(x,25,gleam>.35 and "blue" or "glaze")
  c:px(x,26,"cut")
  if gleam<0 then c:px(x,27,"groove") end

  local turn=.5-.5*cos(t-.26+.1*sin(2*t))
  for blade=0,1 do
    local y=30+12*turn+blade*(6+turn)
    local b=floor(y+.5)
    local sparkle=sin(6*t+blade)+.52*cos(19*t-2*blade)
    c:px(x,b-1,y-b<-.26 and "wake" or "mist")
    c:px(x,b,sparkle<-.62 and "snow" or "white")
    c:px(x,b+1,y-b>.34 and "glass" or sparkle>.42 and "wake" or "groove")
    if sparkle>.15 and (x*137+blade*43+8)%59<5 then
      c:px(x,b+(blade==0 and -2 or 2),sparkle>1 and "dust" or "mist")
    end
  end
end
return s

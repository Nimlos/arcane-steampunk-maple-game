-- Paper Fleet. The leading bow tugs the ribbon just below the first knot.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"wine","#68172c"}, {"carmine","#aa2030"}, {"poppy","#eb3634"},
  {"peach","#ff8363"}, {"wheat","#ffdc84"}, {"gleam","#fff5c3"},
  {"saffron","#ffc32e"}, {"ochre","#de8423"}, {"umber","#87401f"},
  {"oak","#c68143"}, {"shaving","#ffbc65"}
}) do palette[#palette+1] = colour end
local s = px.sprite{w=136, h=130, palette=palette}
local c = s:layer("Finish cord")
local function rod(x,y,bottom,ramp)
  for i,t in ipairs(ramp) do c:line(x+i-1,y,x+i-1,bottom,t) end
end
local function band(x,y)
  c:rect(x-4,y,9,5,"outline")
  rod(x-3,y+1,y+3,{"umber","wheat","brass","ochre","umber","leather_d","brass"})
  c:line(x-2,y+1,x+1,y+1,"gleam")
  c:line(x-1,y+3,x+2,y+3,"leather_d")
end
local function flag(x,y)
  rod(x-2,y-6,128,{"outline","wheat","brass","brass_d","outline"})
  for _,v in ipairs({y+21,88,120}) do band(x,v) end
  band(x,y-2)
  c:line(x-1,y-5,x-1,y-3,"gleam")
  c:line(x-1,y+3,x-1,y+13,"gleam")
  c:line(x-1,103,x-1,117,"oak")
  -- The upper point lifts in the breeze. The lower fold catches the sun.
  local function fold(t,p)
    for _,a in ipairs(p) do a[1],a[2]=x+a[1],y+a[2] end
    c:poly(p,t)
  end
  fold("leather_d",{{2,1},{13,0},{27,-4},{18,7},{27,12},{17,15},{3,21}})
  fold("ochre",{{3,2},{13,1},{25,-3},{16,7},{24,12},{16,14},{4,19}})
  fold("saffron",{{4,2},{13,1},{24,-2},{16,6},{7,4}})
  fold("wheat",{{4,2},{12,1},{24,-2},{13,3}})
  fold("saffron",{{5,3},{15,8},{24,12},{16,13},{5,18},{7,10}})
  fold("wheat",{{6,4},{15,8},{20,11},{12,10}})
  c:line(x+4,y+2,x+10,y+6,"gleam")
end
flag(10,26)
flag(72,12)

-- Two turns around each cleat. A shallow belly carries the pull of the bow.
for x=10,72 do
  local t=(x-10)/62
  local y=math.floor(65.5-3*t+17*t*(1-t))
  c:px(x,y-1,x%14<5 and "peach" or "poppy")
  c:px(x,y,"carmine")
  c:px(x,y+1,"wine")
end
for _,p in ipairs({{10,65},{72,62}}) do
  local x,y=table.unpack(p)
  for d=-3,0,3 do
    c:line(x-3,y+d+1,x+3,y+d,"wine")
    c:line(x-3,y+d,x+3,y+d-1,"poppy")
    c:line(x-2,y+d-1,x,y+d-1,"peach")
  end
end

-- Oak frame and flanged drum. Keep the crank clear of the winding.
local leg={"outline","shaving","oak","leather","leather_d","outline"}
for _,x in ipairs({85,119}) do
  rod(x-3,85,128,leg)
  band(x,116)
end
for i,t in ipairs(leg) do c:line(86,106+i,118,106+i,t) end
local function wheel(x)
  c:ellipse(x,85,9,19,"outline",true)
  c:ellipse(x,85,8,18,"leather",true)
  c:ellipse(x-1,83,7,16,"shaving",true)
  c:ellipse(x,86,7,16,"oak",true)
  c:ellipse(x+1,85,5,14,"leather_d",true)
  c:ellipse(x+2,86,4,12,"leather",true)
  c:line(x+1,75,x+1,95,"brass_d")
  c:line(x-1,67,x+2,67,"gleam")
end
wheel(91)
for x=91,113 do
  for v=-13,13 do
    local seam=(x+math.floor(v*.15))%4
    local t="poppy"
    if math.abs(v)==13 then t="wine"
    elseif v>8 or seam==0 then t=v>3 and "wine" or "carmine"
    elseif v>3 then t="carmine"
    elseif v< -4 and v> -10 then t=seam==1 and "wheat" or "peach" end
    c:px(x,85+v,t)
  end
end
wheel(116)
for _,x in ipairs({85,119}) do
  c:circle(x,85,5,"outline",true)
  c:circle(x,85,4,"brass",true)
  c:circle(x-1,84,2,"wheat",true)
  c:circle(x,85,2,"leather_d",true)
end
rod(124,82,96,leg)
for i,t in ipairs(leg) do c:line(118,81+i,127,81+i,t) end
band(128,94)
return s

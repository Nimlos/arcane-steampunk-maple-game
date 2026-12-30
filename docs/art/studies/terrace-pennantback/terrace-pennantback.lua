-- Terrace Pennantback • N07 uplands, 96 × 84 profile study, anchor (48,74).
-- Adapted from the meadow Pennantback. The host moves 4 px/pose in each gait.
-- Double Stamp is stationary. Launch turf at pose 8. Hold defeat's last cel.
local palette=require("palette")
for _,swatch in ipairs({
 {"fjord","#154061"},{"lake","#08697b"},{"lagoon","#08b4aa"},{"dew","#63f6ca"},
 {"ember","#983338"},{"flare","#e86224"},{"sun","#ff9f18"},{"butter","#ffde58"},
 {"umber","#48283a"},{"russet","#703239"},{"honey","#a54931"},{"wheat","#e97c36"},
 {"dusk","#aa8190"},{"oat","#e3c2a0"},{"cream","#fff0ca"},{"white","#ffffec"},
}) do palette[#palette+1]=swatch end
local s=px.sprite{w=96,h=84,palette=palette}
local function round(n) return math.floor(n+.5) end
local c
-- Pivot each part in its own plane before placing the ink contour.
local function pivot(x,y,degrees,width)
 local a=math.rad(degrees or 0)
 local co,si=math.cos(a),math.sin(a)
 local function points(...)
  local v,t={...},{}
  for i=1,#v,2 do
   local u,w=v[i]*(width or 1),v[i+1]
   t[#t+1]={round(x+co*u-si*w),round(y+si*u+co*w)}
  end
  return t
 end
 return function(col,...) c:poly(points(...),col) end,
        function(col,...) c:path(points(...),col) end
end

-- Two distinct fans with a deep notch between. The warm fan lags behind
-- the cooler one when they flare. Each plume has a pale band and a sun spot.
local function flag(x,y,angle,lag,spread,lift)
 for _,side in ipairs({1,-1}) do
  local base,mid,high,glint="fjord","lake","lagoon","dew"
  if side==1 then base,mid,high,glint="ember","flare","sun","butter" end
  for _,i in ipairs({1,-1,0}) do
   local h=(side==1 and -27 or -25)+math.abs(i)*4-lift
   local p,l=pivot(x,y,angle+(side*1.78+i)*spread+lag*(side==1 and 1 or .35))
   p(base,0,2,-4,-10,-4,h+6,-1,h,2,h+2,4,h+8,3,-7)
   p(mid,-1,-2,-3,-9,-3,h+6,-1,h,2,h+3,3,h+8,2,-8)
   p(high,-2,-7,-3,h+6,-1,h,1,h+2,3,h+8,1,h+11,0,h+8)
   p(glint,-3,h+7,-2,h+3,-1,h,0,h+1,-1,h+5)
   p(base,-2,h+6,0,h+3,2,h+6,0,h+9)
   p(side==1 and "dew" or "butter",-1,h+6,0,h+4,1,h+6,0,h+7)
   l("white",-1,h+5,0,h+5)
   l(glint,-3,h+11,-1,h+13,2,h+10)
   l("cream",-2,h+10,-1,h+11,2,h+9)
   l(high,-1,h+14,0,-6)
  end
 end
end

local function leg(x,y,foot,front,far)
 local tx,ty,kx,ky=table.unpack(foot)
 local p,l=pivot(0,0)
 local sock=far and "hair_d" or "hair"
 local coat=far and "umber" or "russet"
 local mid=far and "russet" or "honey"
 local knee=foot[5] or (front and x-2 or x+2)
 local bend=math.min(69,y+6)
 -- Leading stifle and trailing hock on the hind leg.
 p(coat,x-4,y-2,x+4,y-2,knee+2,bend,kx+1,ky,kx-2,ky,knee-4,bend-2)
 p(mid,x-4,y-1,x+2,y-2,knee+1,bend-1,knee-2,bend,kx-1,ky-2,knee-4,bend-2)
 p("hair_d",kx-2,ky-2,kx+1,ky-1,tx+1,ty-1,tx-1,ty-1)
 l(sock,kx-1,ky-2,kx-1,ky,tx-1,ty-2,tx,ty-2,kx,ky)
 if not far then
  l("wheat",x-3,y+1,x-2,y+3)
  if not front then l("cream",x-1,y,x,y-1,x+1,y-1) end
  l("hair_l",kx-1,ky-1,kx-1,ky+1)
 end
 p("outline",tx-1,ty-2,tx+1,ty-2,tx+3,ty,tx-1,ty)
 l(far and "hair" or "hair_l",tx,ty-2,tx+1,ty-2)
end

local function torso(x,y,width,pitch)
 local p,l=pivot(x,y,pitch,width)
 p("umber",-16,1,-16,-4,-12,-9,-6,-10,2,-8,12,-10,16,-5,15,4,10,10,3,9,-7,7,-13,7)
 p("russet",-16,0,-15,-5,-11,-9,-6,-10,1,-8,12,-9,14,2,9,7,0,6,-6,4,-13,6)
 p("honey",-16,-1,-15,-5,-11,-9,-6,-10,1,-8,12,-9,9,1,7,4,0,3,-4,1,-7,4,-14,4)
 p("wheat",-15,-4,-11,-9,-6,-10,1,-8,10,-8,5,-5,-4,-6,-9,-4)
 l("cream",-14,-6,-11,-9,-6,-9)
 p("oat",-7,6,-4,4,4,6,9,5,11,8,6,9,1,8)
 p("cream",-7,6,-4,4,4,6,1,7)
 p("cream",-16,-3,-14,-5,-12,-4,-14,0,-12,4,-15,3)
 for _,q in ipairs({{-9,-5},{-4,-3},{1,-4},{-7,0},{-1,0}}) do
  local a,b=table.unpack(q)
  p("white",a-1,b+1,a-1,b,a+1,b,a+1,b+1,a,b+2)
 end
end

local function ruff(x,y,hx,hy)
 local p,l=pivot(0,0)
 p("dusk",x-8,y-7,hx-6,hy-2,hx+3,hy+4,x+10,y+2,x+10,y+6,x+6,y+5,x+4,y+11,x,y+7,x-5,y+9,x-4,y+3,x-10,y+2,x-7,y-3,x-12,y-3)
 p("oat",x-9,y-5,hx-6,hy-3,hx+4,hy+3,x+9,y+1,x+9,y+4,x+5,y+2,x+4,y+9,x,y+5,x-4,y+7,x-3,y+1,x-9,y+1,x-5,y-4)
 p("cream",x-10,y-4,hx-6,hy-3,hx+3,hy+3,x+7,y-2,x+6,y+1,x+3,y,x+3,y+6,x-1,y+2,x-3,y+4,x-2,y-1,x-8,y,x-5,y-5)
 p("white",x-10,y-4,hx-5,hy-4,hx-4,hy+3,x-2,y+1,x-3,y-3,x-7,y-1,x-4,y-5)
 l("white",x+3,y-2,x+4,y-1)
end

local function head(x,y,angle,ear,shut)
 local p,l=pivot(x,y,angle)
 -- Two short leaf blades with a notch and a warm central rib.
 p("dusk",3,-4,6,-12,10,-16,10,-10,7,-7,5,-4)
 p("cream",4,-5,6,-11,10,-16,9,-11)
 l("white",6,-11,9,-14)
 p("umber",-8,1,-7,-5,-2,-8,5,-7,8,-4,9,0,14,3,13,7,6,8,1,7,-5,6)
 p("russet",-7,1,-6,-5,-2,-8,5,-7,8,-4,9,1,13,4,9,6,3,5,-3,6)
 p("honey",-6,-1,-3,-7,2,-7,7,-5,8,0,12,3,7,4,0,3,-4,4)
 p("wheat",-4,-4,-2,-7,5,-6,7,-4,0,-4,-3,-1)
 p("oat",-4,4,0,2,5,4,10,2,13,4,12,7,5,7)
 p("cream",-3,4,0,2,5,4,10,2,13,4,12,6,5,6)
 l("hair",7,5,10,6,12,5)
 p("hair_d",10,2,14,2,14,4,12,5)
 l("hair_l",11,2,12,2)
 p("hair_d",-5,-5,-10,-4,-15,-7-ear,-17,-12-ear,-10,-11-ear,-5,-8)
 p("wheat",-5,-6,-11,-6-ear,-15,-9-ear,-16,-12-ear,-10,-11-ear,-6,-8)
 p("umber",-6,-6,-11,-6-ear,-14,-10-ear,-10,-9-ear)
 l("flare",-11,-8-ear,-8,-7)
 l("cream",-16,-12-ear,-11,-11-ear)
 p("dusk",-2,-6,-5,-11,-5,-17,-1,-15,0,-11,2,-13,1,-10,0,-6)
 p("cream",-2,-7,-5,-11,-5,-17,-1,-14,0,-10,1,-12,0,-8)
 l("white",-5,-16,-5,-12,-3,-10)
 l("oat",-3,-13,-1,-10,-1,-7)
 p("wheat",-5,-4,-2,-7,3,-6,0,-4,-4,-3,-3,-1,-7,-2)
 l("cream",-5,-4,-2,-6,1,-6)
 l("cream",-1,-2,1,-4,5,-4)
 l("umber",-4,1,-1,0)
 l("cream",-3,2,-1,1)
 if shut then
  l("outline",-1,0,2,1,5,0)
 else
  p("outline",-1,-2,3,-3,5,-2,5,1,3,3,1,3,0,0)
  p("lake",1,-1,4,-1,4,1,3,2,1,1)
  l("outline",3,-1,3,1)
  l("dew",1,1,2,2)
  l("white",1,-2,2,-2)
 end
end

local stand={{40,72,37,62},{51,72,50,62},{30,72,29,62},{59,72,58,62}}
local function draw(k,feet,frontal)
 local x,y,hx,hy,tilt,tail,lag,ear=table.unpack(k)
 local width=k.width or 1
 -- Pivot the shoulder up as both forelegs leave the turf.
 local angle=math.rad(k.pitch or 0)
 local dx,dy=10*width*math.cos(angle),10*width*math.sin(angle)
 local hip,shoulder=round(x-dx),round(x+dx)
 local hind,chest=round(y-dy),round(y+dy)
 flag(round(x-1.4*dx),round(y-1.4*dy)-5,tail,lag,k.front and 7 or k.spread or 14,k.lift or 0)
 leg(hip+3,hind,feet[1],false,true)
 leg(shoulder-3,chest,feet[2],true,true)
 torso(x,y,width,k.pitch)
 leg(hip,hind,feet[3],false,false)
 leg(shoulder,chest,feet[4],true,false)
 ruff(shoulder+2,chest,hx,hy)
 if k.front then frontal(hx,hy,ear) else head(hx,hy,tilt,ear,k.shut) end
 c:outline("outline")
end
local rest={45,49,65,36,0,-29,0,0}

-- Each gait row holds the two far legs, then the two near legs. Hoof x/y,
-- joint x/y. Consecutive plants move four pixels against host travel.
local gait={
 {{34,63,27,57},{57,72,56,62},{22,65,25,60},{69,68,64,59}},
 {{39,68,32,61},{53,72,53,63},{30,65,25,60},{65,72,62,62}},
 {{40,72,34,63},{49,72,51,63},{36,69,28,62},{61,72,59,64}},
 {{36,72,31,62},{44,66,50,62},{43,72,37,62},{57,72,56,63}},
 {{32,72,29,61},{47,63,54,60},{39,72,33,62},{53,72,55,62}},
 {{28,72,27,60},{55,63,60,58},{35,72,31,61},{46,67,54,60}},
 {{23,67,26,57},{60,65,61,57},{31,72,29,60},{50,62,57,57}},
 {{23,61,25,55},{61,72,59,60},{27,69,28,59},{59,62,64,56}},
}
-- Body centre, eye pivot, brow tilt, tail pitch, tip lag, ear lift.
local idle={
 rest,{45,48,65,35,0,-23,-1,1},{45,48,65,34,-3,-19,-3,1},
 {45,48,65,34,-4,-20,1,-2},{45,49,65,35,-2,-26,4,2},
 {45,50,65,37,2,-33,4,0},{45,50,66,38,5,-36,1,-1,shut=true},
 {45,49,66,37,3,-34,-2,0},
}
local patrol={
 {45,48,66,36,3,-44,-1,-1},{45,50,66,39,7,-42,-4,-2},
 {45,51,67,40,8,-33,-7,-3},{45,50,67,39,5,-22,-5,-2},
 {45,49,66,36,2,-17,-4,0},{45,47,65,34,0,-21,3,1},
 {45,46,65,33,-3,-30,6,2},{45,46,66,33,-1,-39,5,1},
}
local pursuit={
 {45,49,69,42,12,-67,-4,-4},{45,51,69,45,17,-61,-6,-5},
 {45,51,69,46,20,-53,-6,-6},{45,50,69,44,18,-48,-3,-5},
 {45,49,68,42,14,-49,2,-4},{45,47,68,40,10,-55,4,-3},
 {45,46,68,39,8,-63,6,-3},{45,46,69,39,9,-68,3,-4},
}
-- Pivot through a frontal pose. The tail passes behind the head.
local turn={
 rest,{46,50,59,37,3,-21,-4,2,width=.79,
       feet={{42,72,39,62},{50,70,51,61},{33,69,31,61},{57,72,56,62}}},
 {48,51,50,37,0,6,4,1,width=.54,front=true,
       feet={{44,72,41,62},{50,72,50,62},{38,72,38,63},{57,70,57,62}}},
 {48,50,51,36,0,9,1,2,width=.54,front=true,
       feet={{44,72,41,62},{50,72,50,62},{38,70,38,62},{57,72,57,62}}},
 {46,49,60,35,-3,-15,3,2,width=.79,
       feet={{42,70,39,61},{50,72,51,61},{33,72,31,61},{57,69,56,61}}},
 rest,
}
local hurt={
 {42,49,61,36,-9,-24,-4,-2,shut=true},
 {40,47,56,31,-16,-13,-5,-4,shut=true,
  feet={{40,72,35,62},{51,69,51,61},{30,72,27,61},{58,67,56,61}}},
 {41,48,57,32,-14,-9,1,-2,shut=true,
  feet={{40,72,36,62},{51,71,51,62},{30,72,27,61},{58,69,56,62}}},
 {43,51,62,39,4,-22,5,1},{45,50,65,38,3,-32,3,0},
}
local down={{40,72,33,69},{62,72,59,70},{35,72,28,68},{70,72,62,70}}
local defeat={
 hurt[1],hurt[2],
 {42,52,61,41,9,-29,6,0,shut=true},
 {43,57,65,50,21,-54,9,-3,shut=true,
  feet={{41,72,34,67},{57,72,54,67},{30,72,26,66},{64,72,60,67}}},
 {45,61,68,62,15,-79,8,-4,shut=true,spread=11,feet=down},
 {45,59,67,58,11,-94,8,-3,shut=true,spread=9,feet=down},
 {45,61,68,62,12,-107,2,-5,shut=true,spread=9,feet=down},
 {45,61,68,63,8,-112,0,-6,shut=true,spread=8,feet=down},
}
-- Double Stamp. Wind up on the hocks and unfurl both fans. The rear
-- hooves brace in place while the forefeet tuck back under the chest.
local function brace(far,near)
 return {{40,72,37,62},far,{30,72,29,62},near}
end
local impact=brace({54,72,53,64},{63,72,60,64})
local attack={
 {45,50,65,38,3,-30,-4,1},
 {44,52,64,41,7,-22,-5,2,lift=2},
 {43,48,61,33,1,-17,-7,0,pitch=-14,lift=4,
  feet=brace({51,66,54,57},{60,66,61,57})},
 {42,45,61,27,-5,-19,-6,3,pitch=-27,lift=7,spread=12,
  feet=brace({49,60,55,51,50},{59,60,64,51,56})},
 {41,43,59,23,-10,-20,-4,4,pitch=-37,lift=10,spread=11,
  feet=brace({49,57,56,48,50},{59,57,66,48,56})},
 {41,42,59,22,-9,-20,0,4,pitch=-39,lift=11,spread=11,
  feet=brace({50,56,57,47,50},{60,56,67,47,56})},
 {43,45,64,31,9,-18,2,1,pitch=-24,lift=10,spread=12,
  feet=brace({54,61,56,52,52},{64,61,66,52,58})},
 -- 700 ms. Hooves land together, head and ears follow through.
 {46,53,69,50,24,-7,1,-5,pitch=11,lift=8,feet=impact},
 {46,54,69,54,31,-13,5,-2,pitch=14,lift=6,feet=impact,shut=true},
 {46,51,68,45,17,-22,4,0,pitch=6,lift=4,feet=brace({52,70,51,61},{63,72,60,64})},
 {45,49,66,37,3,-33,2,2,lift=2,feet=brace({51,72,50,62},{61,70,58,61})},
 {45,48,65,35,-2,-32,-3,1},
}

local function frontal(x,y,ear)
 for _,sign in ipairs({-1,1}) do
  local p,l=pivot(x,y,0,sign)
  p("umber",5,-1,11,-3,17,-9-ear,11,-9-ear,5,-6)
  p("wheat",5,-4,10,-8-ear,16,-9-ear,11,-6-ear)
  p("dusk",2,-6,4,-12,9,-16,8,-10,5,-6)
  p("cream",2,-6,4,-12,9,-16,7,-11)
  p("russet",0,-8,5,-7,9,-3,8,2,4,7,0,8)
  p("honey",0,-8,5,-7,8,-3,7,1,2,6,0,6)
  p("wheat",0,-8,5,-7,7,-4,3,-5,0,-1)
  p("cream",0,2,7,3,4,6,0,7)
  p("outline",3,-2,7,-2,6,1,4,2,3,1)
  l("lake",4,1,5,0)
  l("white",5,-2,5,-1)
  p("hair_d",0,3,2,3,1,5,0,5)
 end
end
local frame=0
for _,clip in ipairs({
 {"idle",idle,150},{"patrol",patrol,100},{"turn",turn,100},
 {"pursuit",pursuit,50},{"hurt",hurt,50},{"defeat",defeat,100},{"attack",attack,100},
}) do
 local name,keys,ms=table.unpack(clip)
 for _,side in ipairs({"right","left"}) do
  local start=frame+1
  for i,key in ipairs(keys) do
   frame=frame+1
   c=s:cel("Terrace Pennantback",frame)
   local run=name=="patrol" or name=="pursuit"
   draw(key,run and gait[i] or key.feet or stand,frontal)
   if (side=="left")~=(name=="turn" and i>3) then
    for y=0,83 do
     for x=1,47 do
      local tone=c:get(x,y)
      c:px(x,y,c:get(96-x,y))
      c:px(96-x,y,tone)
     end
    end
   end
   s:duration(frame,ms)
  end
  s:tag(name.."_"..side,start,frame)
 end
end
return s

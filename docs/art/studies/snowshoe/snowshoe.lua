-- Snowshoe, N04. Draft side study in winter coat, 92 x 82. The host moves
-- (46,70) along the ground and supplies the entire Powder Kick trajectory.
local palette = require("palette")
for _,sw in ipairs({
  {"night","#302339"},{"slate","#595372"},{"shade","#8f91b8"},{"haze","#c4cee4"},
  {"frost","#e6edfa"},{"snow","#fff8e4"},{"glint","#fffef8"},
  {"mahogany","#723547"},{"bark","#ac4a32"},{"fox","#df7236"},{"honey","#ffb65d"},
  {"berry","#bd5261"},{"petal","#fa9183"},{"shell","#ffd1a1"},
  {"blue","#163388"},{"sapphire","#1082ec"},{"spark","#66f3ff"},
}) do palette[#palette+1]=sw end
local s=px.sprite{w=92,h=82,palette=palette}
local function round(x) return math.floor(x+.5) end

local function draw(c,face,k)
  -- Local coordinates follow each joint. Angle is measured from the upright.
  local function at(x,y,angle,scale)
    local a=math.rad(angle or 0)
    local co,si=math.cos(a),math.sin(a)
    local function coords(...)
      local v,t={...},{}
      if scale then for i=2,#v,2 do v[i]=v[i]*scale end end
      for j=1,#v,2 do
        t[#t+1]={46+face*round(x+co*v[j]-si*v[j+1]),70+round(y+si*v[j]+co*v[j+1])}
      end
      return t
    end
    return function(col,...) c:poly(coords(...),col) end,
           function(col,...) c:path(coords(...),col) end
  end
  local function ear(x,y,angle,far)
    local p,l=at(x,y,angle)
    p("night",-3,2,-6,-12,-6,-20,-4,-27,-1,-30,2,-29,5,-23,5,-13,2,2)
    p(far and "shade" or "haze",-2,1,-5,-11,-5,-21,-3,-23,0,-20,2,-23,4,-21,4,-12,1,1)
    p(far and "haze" or "snow",-3,-3,-5,-14,-5,-21,-3,-23,-2,-18,-2,-13,0,-5)
    p("berry",-1,-6,-2,-16,0,-20,2,-17,2,-11,0,-5)
    p("petal",0,-6,0,-13,1,-16,2,-13,1,-7)
    l("shell",1,-9,1,-6)
    l("slate",-4,-24,-2,-27,0,-28)
    l("shade",-2,-27,-1,-28)
  end

  -- A pronounced furry flange runs back from three blunt toes.
  local function foot(x,y,far,angle)
    local p,l=at(x,y,angle)
    p("slate",-11,-1,-12,-5,-7,-4,-8,-7,0,-6,6,-9,10,-8,13,-5,13,-2,10,0,-7,0)
    p(far and "shade" or "haze",-10,-4,-6,-3,-6,-6,2,-5,7,-8,10,-7,12,-5,12,-2,9,-1,-6,-1)
    p(far and "haze" or "snow",-8,-4,-2,-4,-3,-6,1,-5,6,-8,10,-7,12,-5,11,-4,4,-3,-4,-3)
    l(far and "shade" or "frost",-7,-3,1,-2,4,-3)
    l("shade",4,-2,4,-4,6,-5)
    l("shade",9,-2,9,-4,10,-5)
    l(far and "haze" or "glint",4,-6,7,-7,8,-7)
  end
  local x,y=k.x or -6,k.y or -17
  local hx,hy=k.hx or 12,k.hy or -29
  local fx,fy=k.fx or -5,k.fy or -2
  local ax,ay=k.ax or 10,k.ay or -2
  local function arm(dx,dy,far)
    local p,l=at(0,0)
    local u,v=hx-4,hy+11
    p("slate",u-4,v-5,u+2,v-3,dx+2,dy-6,dx+6,dy-5,dx+8,dy-2,dx+6,dy,dx-3,dy)
    p(far and "shade" or "haze",u-3,v-4,u+1,v-2,dx+1,dy-5,dx+5,dy-4,dx+7,dy-2,dx+4,dy-1,dx-2,dy-1)
    l(far and "haze" or "snow",u-1,v-2,dx,dy-4,dx+4,dy-4,dx+5,dy-3)
    l("shade",dx+3,dy-1,dx+4,dy-3)
  end
  foot(fx+(k.back or 5),fy-(k.split or 1),true,k.angle)
  arm(ax+5,ay-1,true)
  local p,l=at(x-20,y+(k.tail or -3))
  p("shade",7,1,1,5,-4,4,-8,-1,-7,-5,-9,-8,-4,-7,-2,-10,3,-8,6,-5)
  p("frost",2,3,-3,2,-7,-2,-6,-5,-8,-7,-4,-6,-2,-9,2,-7,5,-3)
  p("snow",-6,-3,-6,-6,-3,-5,-2,-8,3,-6,2,-3,-2,-1,-1,-3)
  l("glint",-5,-4,-3,-4,-2,-6)

  -- The saddle follows the haunch. White guard hairs break the lower edge.
  p,l=at(x,y,nil,k.squash)
  p("shade",-16,-1,-14,-10,-9,-15,-2,-18,6,-18,12,-15,hx-x,hy-y,
    hx-x+3,hy-y+14,11,12,1,14,-11,11,-16,5)
  p("frost",-15,2,-14,-9,-8,-14,0,-17,9,-14,18,-8,15,4,8,10,1,9,-10,10)
  p("mahogany",-15,-3,-14,-10,-9,-15,-2,-18,6,-18,15,-14,11,-4,6,-5,3,-2,0,-6,-8,-3)
  p("bark",-15,-5,-13,-11,-8,-15,0,-18,6,-18,12,-15,10,-7,4,-9,4,-6,-1,-8,-8,-5)
  p("fox",-14,-9,-9,-15,-2,-18,6,-18,11,-15,4,-14,6,-12,-3,-14,-8,-10,-7,-13)
  l("honey",-10,-14,-4,-17,3,-17)
  l("honey",-6,-13,-4,-14)
  l("shell",-4,-17,-1,-17)
  arm(ax,ay,false)
  p,l=at(hx,hy,nil,k.bib)
  p("shade",-14,-3,-18,7,-15,6,-17,13,-13,12,-9,19,-8,16,-3,21,3,18,6,12,9,8,2,0)
  p("frost",-13,-3,-16,5,-12,3,-15,11,-10,9,-8,16,-6,13,-3,18,1,15,2,17,6,12,4,5)
  p("snow",-9,4,6,8,3,14,2,12,-2,16,-1,12,-6,14,-4,10,-9,11)
  l("glint",-7,7,-5,10,-2,10)

  -- Flex the ankle independently as both soles swing forwards.
  p,l=at(x,y,nil,k.squash)
  local u,v=fx-x,fy-y
  p("slate",-13,3,-10,-5,0,-7,7,-4,10,2,9,7,u-4,v-1,u-9,v-2,-12,9)
  p("haze",-15,1,-10,-6,0,-8,6,-4,9,2,8,6,u-4,v-2,u-9,v-3,-13,8)
  p("frost",-15,0,-11,-7,-3,-11,3,-8,7,-4,8,2,4,6,4,3,-2,7,-1,4,-8,6,-12,4,-13,6)
  p("snow",-15,0,-13,-6,-8,-10,-2,-11,4,-7,6,-4,2,-5,3,-2,-4,-4,-9,0,-8,-3)
  l("glint",-13,-4,-9,-8,-5,-9)
  p("fox",-14,-6,-12,-10,-6,-13,-8,-10,-3,-12,-5,-9,-11,-8,-12,-6)
  l("honey",-12,-9,-10,-10)
  foot(fx,fy,false,k.angle)

  ear(hx+2,hy-8,k.far or 10,true)
  ear(hx-6,hy-7,k.ear or -25,false)
  p,l=at(hx,hy)
  p("shade",-12,1,-10,-7,-5,-11,3,-12,10,-8,14,-2,17,1,15,6,10,9,3,10,-3,9,-7,11,-6,8,-13,8,-11,5,-16,4)
  p("frost",-12,1,-10,-7,-5,-11,3,-12,10,-8,14,-2,16,2,13,6,6,9,0,7,-5,9,-4,6,-11,7,-9,4,-14,3)
  p("snow",-12,0,-10,-7,-5,-11,-9,-14,-3,-13,-1,-16,3,-12,8,-10,12,-6,14,-2,10,0,-3,1,-8,4,-7,1)
  p("haze",-10,-7,-6,-6,-8,-9,-2,-6,-5,-1,-10,1,-8,-2,-12,-2)
  l("glint",-5,-11,0,-11,4,-10)
  p("snow",-6,4,1,2,9,3,14,0,16,2,13,6,8,7,3,5,-1,6,0,4)
  p("mahogany",13,1,17,1,16,3,15,4)
  l("petal",14,1,16,1)
  l("slate",15,4,13,5,11,4)
  l("slate",6,4,2,4)
  l("shade",7,5,4,6)
  if k.shut then
    l("night",0,0,3,-2,7,0)
    l("night",2,-1,6,-1)
  else
    p("night",-1,-3,2,-6,6,-6,8,-4,8,0,6,2,2,2,0,0)
    p("blue",1,-3,3,-5,6,-5,7,-3,7,0,5,1,2,0)
    p("sapphire",1,-2,4,0,7,-2,7,0,5,1,3,1,1,0)
    p("outline",3,-4,6,-4,6,-2,5,-1,3,-1)
    l("spark",3,1,5,1,6,0)
    p("glint",2,-4,3,-4,3,-3,2,-3)
    l("snow",6,-2,6,-2)
  end
  c:outline("outline")
end
-- A bound starts with hind-foot contact. The forepaws take weight four
-- frames later, pulling back four pixels a pose while the haunch folds.
local function bound(fast)
  local lean=fast and 5 or 0
  local h=fast and 4 or 0
  local a=fast and -23 or 0
  return {
    {fx=1,ax=11,ay=-7,hx=11,hy=-26,ear=-39+a,far=-9+a,tail=-4},
    {fx=-3,ax=10,ay=-8,y=-16,hx=13,hy=-25,ear=-35+a,far=-3+a,tail=-6},
    {fx=-7,ax=13,ay=-9,y=-18,hx=15,hy=-29,ear=-42+a,far=-10+a,tail=-3},
    {fx=-12,fy=-6,angle=16,ax=16+lean,ay=-7,y=-21-h,hx=16+lean,hy=-31-h,ear=-54+a,far=-26+a,tail=0},
    {fx=-17,fy=-10-h,angle=27,ax=18+lean,ay=-2,y=-22-h,hx=16+lean,hy=-29-h,ear=-66+a,far=-43+a,tail=1},
    {fx=-15,fy=-12-h,angle=16,ax=14+lean,y=-21-h,hx=16+lean,hy=-24,ear=-61+a,far=-38+a,tail=-2},
    {fx=-7,fy=-11-h,angle=-6,ax=10+lean,y=-20,hx=14+lean,hy=-22,bib=.9,ear=-48+a,far=-24+a,tail=-7},
    {fx=1,fy=-6,angle=-12,ax=6+lean,ay=-4,y=-18,hx=12,hy=-23,ear=-42+a,far=-14+a,tail=-6},
  }
end
local rest={}
local down={x=-7,y=-10,squash=.55,bib=.43,hx=12,hy=-13,ax=19,fx=-8,ear=-102,far=-91,tail=-1,shut=true}
local clips={
  {"idle",150,{
    rest,{hy=-30,far=14,ear=-21,tail=-4},{y=-18,hy=-30,far=19,ear=-17,tail=-5},
    {y=-18,hy=-30,hx=13,far=23,ear=-18,tail=-4},{hx=13,far=14,ear=-25},
    {hy=-28,far=4,ear=-38,shut=true},{hy=-28,far=7,ear=-44,tail=-2},
    {far=12,ear=-35,tail=-2},
  }},
  {"patrol",100,bound(false)},
  {"turn",100,{
    rest,{x=-5,hx=8,hy=-27,ear=-41,far=18,ax=7,ay=-5},
    {x=-2,hx=2,hy=-30,ear=-30,far=30,fx=-1,fy=-4,ax=4,ay=-8,shut=true},
    {x=-2,hx=3,hy=-30,ear=-34,far=23,fx=-1,fy=-4,ax=5,ay=-8},
    {x=-4,hx=10,hy=-26,ear=-41,far=1,ax=8},rest,
  }},
  {"pursuit",50,bound(true)},
  {"hurt",50,{
    {x=-9,hx=7,hy=-26,shut=true,ear=-15,far=24},
    {x=-11,hx=3,hy=-29,shut=true,ear=6,far=45,ax=7,ay=-6,tail=-6},
    {x=-10,hx=5,hy=-30,shut=true,ear=-11,far=36,ax=6,ay=-9,tail=-7},
    {x=-8,hx=9,hy=-27,ear=-43,far=11,ax=8,ay=-4},rest,
  }},
  {"defeat",100,{
    {hx=8,hy=-27,ear=-10,far=22,shut=true},
    {x=-9,hx=5,hy=-30,ear=-26,far=19,ax=7,ay=-10,shut=true},
    {x=-9,hx=7,hy=-27,ear=-50,far=-7,ax=12,ay=-8,shut=true},
    {x=-8,y=-14,squash=.82,bib=.75,hx=11,hy=-20,ear=-73,far=-31,ax=17,shut=true},
    {x=-7,y=-10,squash=.53,bib=.43,hx=13,hy=-13,ax=20,fx=-9,ear=-86,far=-64,tail=-5,shut=true},
    {x=-7,y=-11,squash=.62,bib=.52,hx=12,hy=-14,ax=19,fx=-8,ear=-99,far=-79,tail=-3,shut=true},
    down,down,
  }},
  -- One ear folds first. Tuck both feet, snap the hocks straight at
  -- 700 ms and let the ears rise separately after the landing.
  {"attack",100,{
    {ear=-42,far=13,hx=11,hy=-28,fx=-4},
    {ear=-68,far=8,hx=10,hy=-26,fx=-2,ax=11},
    {ear=-84,far=-4,hx=9,hy=-24,fx=0,ax=12,tail=-5},
    {ear=-91,far=-22,hx=8,hy=-23,fx=2,ax=13,y=-15,squash=.9,bib=.9,tail=-6},
    {ear=-89,far=-51,hx=7,hy=-22,fx=3,ax=14,y=-15,squash=.9,bib=.9,tail=-7,shut=true},
    {ear=-79,far=-59,hx=6,hy=-29,fx=4,ax=11,ay=-8,y=-18},
    {ear=-85,far=-68,hx=4,hy=-35,fx=11,fy=-8,angle=-21,ax=9,ay=-14,y=-20,tail=1,split=5},
    {ear=-93,far=-73,hx=3,hy=-36,fx=24,fy=-10,angle=-34,ax=10,ay=-16,y=-19,tail=2,split=8,back=-2},
    {ear=-90,far=-72,hx=5,hy=-32,fx=19,fy=-8,angle=-28,ax=11,ay=-12,y=-18,tail=1,split=4},
    {ear=-85,far=-55,hx=10,hy=-23,fx=5,ax=14,y=-15,squash=.9,bib=.9,tail=-5,shut=true},
    {ear=-60,far=-11,hx=13,hy=-25,fx=-2,ax=12,tail=-6},
    {ear=-32,far=8,hx=12,hy=-28,fx=-5},
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local name,ms,poses=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local start=frame+1
    for i,k in ipairs(poses) do
      frame=frame+1
      draw(s:cel("hare",frame),name=="turn" and i>3 and -dir or dir,k)
      s:duration(frame,ms)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),start,frame)
  end
end
return s

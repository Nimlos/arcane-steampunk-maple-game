-- Sunplate | N06 cistern paths. Proposal. Foot anchor (54,72).
-- Only the animal lives here. The lane supplies travel, grit and shade.
local palette=require("palette")
for _,swatch in ipairs({
  {"groove","#472034"},{"wine","#77283a"},{"clay","#ac4130"},
  {"copper","#e7672b"},{"honey","#ff9c32"},{"pollen","#ffda65"},
  {"cream","#fff6be"},{"pine","#263037"},{"moss","#425240"},
  {"olive","#7c8937"},{"leaf","#c1c04d"},{"lime","#f6e481"},
  {"pool","#157882"},{"water","#42d6cb"},{"dew","#e4fff9"}
}) do palette[#palette+1]=swatch end
local s=px.sprite{w=108,h=86,palette=palette}
local function round(x) return math.floor(x+.5) end

local function draw(c,k,step)
  local function brush(x,y,a,sx)
    local co,si=math.cos(a or 0),math.sin(a or 0)
    local function pts(...)
      local v,p={...},{}
      for i=1,#v,2 do
        local u,w=v[i]*(sx or 1),v[i+1]
        p[#p+1]={round(x+co*u-si*w),round(y+si*u+co*w)}
      end
      return p
    end
    return function(col,...) c:poly(pts(...),col) end,
           function(col,...) c:path(pts(...),col) end
  end
  local x,y=44+k[1],50+k[2]
  local function foot(front,near,offset,lift)
    local ax=x+(front and 13 or -15)
    local bx=44+(front and 16 or -20)+(near and 0 or 10)+offset
    if k.pivot then bx=54+(front and 1 or -1)*(near and 18 or 13) end
    local by=70-lift
    local p,l=brush(bx,by)
    local u,v=ax-bx,y-by
    local knee=front and 3 or -3
    p("outline",u-6,v,u+5,v,6+knee,-10,8,-5,9,-1,8,0,-6,0,-8,-3,-7+knee,-10)
    p("pine",u-5,v,u+4,v,5+knee,-10,7,-4,7,-1,-5,-1,-7,-4,-6+knee,-10)
    if near then
      p("moss",u-5,v,u+3,v,4+knee,-10,5,-4,1,-2,-6,-3,-6+knee,-10)
      p("olive",-6+knee,-10,-1+knee,-13,3+knee,-10,1,-7,-3,-5,-5,-5)
      l("leaf",-5+knee,-10,-3+knee,-11,-1+knee,-11)
      l("moss",-4+knee,-9,-2+knee,-8,0+knee,-9)
      l("leaf",0,-6,2,-7)
    end
    for i=0,2 do
      local t=6-5*i
      p("outline",t-3,0,t-2,-4,t,-5,t+3,-2,t+3,0)
      p(near and "brass" or "leather",t-2,-1,t-1,-3,t,-4,t+2,-1)
      l(near and "cream" or "linen_d",t-1,-2,t,-3,t+1,-2)
    end
  end
  -- Each planted foot moves four pixels back per travelling pose.
  local track={{8,0},{4,0},{0,0},{-4,0},{-8,0},{-6,3},{0,5},{6,3}}
  local function leg(front,near)
    local shift,lift=0,0
    if step then
      local phase=front==near and 0 or 4
      shift,lift=table.unpack(track[(step-1+phase)%8+1])
    elseif front then
      shift,lift=k.paw or 0,k.lift or 0
    end
    foot(front,near,shift,lift)
  end
  leg(false,false)
  leg(true,false)
  local p,l=brush(x,y,k.tail or 0)
  if not k.pivot then
    p("outline",-19,1,-30,3,-38,0,-35,7,-28,11,-14,10)
    p("olive",-20,3,-31,5,-36,2,-33,7,-23,10)
  end
  p,l=brush(x,y)
  p("pine",-26,-6,21,-8,25,5,16,13,-13,13,-24,8)
  p("groove",-17,5,15,6,9,13,-9,13)
  p("brass",-16,6,14,7,10,10,-10,11)
  l("pollen",-10,9,-3,10,4,9)
  leg(false,true)
  leg(true,true)

  -- The raised scutes collect water along the shadow edge of each channel.
  p,l=brush(x,y,k[3])
  p("outline",-33,0,-30,-9,-24,-20,-14,-27,-4,-30,9,-29,19,-24,27,-14,31,-1,23,5,8,9,-12,8,-26,5)
  p("groove",-31,-1,-29,-9,-23,-19,-13,-26,-4,-29,8,-28,18,-23,26,-13,29,-1,20,4,6,7,-12,7,-26,4)
  local function scute(cx,cy,w,h,shade)
    local function plate(color,a,b,r,t)
      p(color,a-r,b-1,a-round(r*.55),b-t,a+round(r*.46),b-t,a+r,b-1,a+r-2,b+t-2,a,b+t,a-r+1,b+t-3)
    end
    plate("groove",cx,cy,w,h)
    plate(shade and "wine" or "clay",cx,cy-1,w-1,h-1)
    plate(shade and "clay" or "copper",cx-1,cy-2,w-2,h-2)
    plate(shade and "copper" or "honey",cx-2,cy-3,w-4,h-4)
    l(shade and "honey" or "pollen",cx-w+1,cy-2,cx-round(w*.55),cy-h,cx+2,cy-h)
    l(shade and "honey" or "cream",cx-round(w*.55),cy-h,cx-2,cy-h)
    l(shade and "honey" or "pollen",cx-3,cy-3,cx-2,cy-5,cx+1,cy-5)
    l("wine",cx+2,cy+h-3,cx+w-3,cy+h-5)
  end
  scute(-12,-19,10,8,false)
  scute(4,-22,11,8,false)
  scute(18,-16,8,7,true)
  scute(-21,-9,9,8,false)
  scute(-5,-10,11,10,false)
  scute(13,-9,10,9,true)
  scute(24,-6,6,6,true)
  p("groove",-33,0,-30,-7,-17,-4,2,-2,18,-3,28,-7,31,-1,18,6,2,8,-14,7,-27,4)
  for _,v in ipairs({{-31,-4,-3},{-22,-2,-1},{-12,0,0},{-1,1,1},{10,1,2},{20,-1,3}}) do
    local a,b,t=table.unpack(v)
    p("clay",a,b,a+9,b-t,a+8,b-t+4,a+4,b+5,a,b+3)
    p("honey",a,b,a+9,b-t,a+6,b-t+2,a+1,b+2)
    l("pollen",a,b,a+5,b-round(t*.5))
  end
  for _,v in ipairs({{-17,-16},{-3,-29},{6,-12},{-15,-2},{18,-4}}) do
    local a,b=table.unpack(v)
    p("pool",a-2,b,a-1,b-2,a+1,b-2,a+2,b,a+1,b+2,a-1,b+2)
    l("water",a-1,b,a,b+1,a+1,b)
    l("dew",a-1,b-1,a,b-1)
    if a==-15 or a==18 then
      local drip=k.drip or 0
      l("water",a,b+3,a-1,b+4+drip)
      l("dew",a-1,b+5+drip,a,b+5+drip)
    end
  end

  -- A folded throat allows the brow to reach well past the leading foot.
  local hx,hy=76+k[4],46+k[5]
  p,l=brush(hx,hy)
  local root=math.min(-9,x+17-hx)
  p("outline",root,-4,-3,-6,8,6,0,14,root+3,13,root-4,9)
  p("moss",root,-3,0,-4,7,6,0,13,root+4,12,root-3,8)
  p("olive",root-2,2,0,-2,4,9,-1,12,root+4,10)
  l("leaf",root+1,5,root+4,8,root+8,9)
  p("outline",-10,-6,0,-11,11,-6,15,0,15,5,11,6,9,10,1,12,-7,9,-10,4)
  p("olive",-9,-5,1,-9,10,-5,14,0,14,4,10,5,8,9,1,11,-6,8,-9,3)
  p("leaf",-8,-1,9,-4,14,0,14,4,9,4,3,7,-4,5)
  p("lime",-2,6,7,5,11,4,8,8,3,9)
  l("outline",2,4,6,5,11,4,13,5)
  l("moss",11,1,12,0)
  l("honey",-7,2,-5,3,-4,2)
  l("pollen",-6,5,-5,5)
  if k.shut then
    l("outline",-3,0,1,2,6,0)
  else
    p("outline",-4,-4,6,-3,6,1,3,4,-1,3,-3,1)
    p("honey",-2,-3,5,-2,4,1,2,3,-1,2)
    p("outline",1,-3,4,-2,4,1,2,2,1,1)
    l("cream",-1,1,1,2)
    l("dew",1,-2,2,-2)
  end

  -- The copper brow pivots down into a vertical shield.
  p,l=brush(hx,hy-3,k[6])
  p("outline",-13,-11,-8,-10,-3,-15,6,-16,13,-11,16,-4,15,2,9,2,4,-1,-3,-3,-12,0,-9,-6)
  p("wine",-11,-10,-8,-9,-2,-14,6,-15,12,-10,15,-3,14,1,10,1,4,-2,-3,-4,-10,-2,-8,-6)
  p("copper",-9,-9,-6,-8,-2,-13,5,-14,11,-10,14,-4,13,-1,4,-4,-2,-6,-8,-4)
  p("honey",-5,-9,-1,-13,5,-14,10,-10,7,-6,2,-8,-5,-7)
  l("pollen",-6,-9,-2,-14,5,-15,9,-12)
  l("cream",-2,-14,2,-14)
  l("clay",6,-13,4,-10,5,-6,9,-3)
  l("pollen",-8,-4,-2,-6,4,-5,10,-2,13,-2)
  l("cream",-5,-5,-2,-6,1,-6)
  p("outline",4,-11,0,-16,-7,-18,-11,-16,-6,-17,-1,-14,0,-11)
  l("pollen",-7,-17,-2,-16,1,-13)
  l("honey",-2,-15,2,-11)
  c:outline("outline")
end
-- Shell shift, rise and pitch, neck reach, head drop, brow angle in radians.
local clips={
  {"idle",150,{
    {0,0,0,0,0,0},{0,-1,0,0,-1,-.04,tail=.04},
    {0,-2,-.03,1,-3,-.08,tail=.1,drip=1},{0,-2,-.03,2,-4,-.08,tail=.13,drip=2},
    {0,-1,0,2,-3,-.06,tail=.1,drip=2},{0,0,.03,1,-1,0,tail=.04,drip=1},
    {0,1,.04,0,1,.06,shut=true},{0,1,0,-1,1,.03},
  }},
  {"patrol",100,{
    {0,1,.05,1,2,.05},{0,0,.05,0,1,.04,tail=.04},
    {0,-2,0,-1,-1,0,tail=.09},{0,-1,-.04,0,-2,-.05,tail=.06},
    {0,1,-.06,1,0,-.04},{0,0,-.04,2,1,0,tail=-.05},
    {0,-2,0,2,-1,.04,tail=-.08},{0,-1,.04,1,0,.05,tail=-.04},
  }},
  {"turn",100,{
    {0,0,0,0,0,0},{4,1,.05,-9,4,.08,paw=-2,lift=3},
    {9,1,0,-22,7,.17,paw=-4,pivot=true},{9,0,0,-22,6,.17,paw=-4,pivot=true},
    {4,0,-.05,-9,1,-.1,paw=-2,lift=3},{0,0,0,0,0,0},
  }},
  {"pursuit",50,{
    {2,2,.12,4,5,.24,tail=.12},{2,0,.1,3,4,.22,tail=.06},
    {1,-3,.05,2,1,.16},{1,-2,.02,3,0,.12,tail=-.06},
    {2,2,0,5,3,.14,tail=-.09},{2,0,.02,6,4,.18},
    {1,-3,.05,6,2,.23,tail=.08},{1,-2,.1,5,3,.24,tail=.16},
  }},
  {"hurt",50,{
    {-3,0,-.08,-5,-3,-.13,shut=true},{-4,-3,-.2,-11,-6,-.38,shut=true,lift=5},
    {-3,-2,-.14,-10,-3,-.25,shut=true,lift=3},{-2,2,.06,-6,3,.13,shut=true},
    {0,1,.03,-2,1,.06},
  }},
  {"defeat",100,{
    {-2,-2,-.08,-3,-3,-.14},{-4,-3,-.18,-7,-5,-.32,shut=true,lift=5},
    {-3,1,-.12,-6,-1,-.14,shut=true,lift=2},
    {-1,6,.05,-4,7,.24,shut=true,paw=3},
    {1,7,.08,-1,10,.54,shut=true,paw=6,drip=1},
    {0,5,.01,-2,8,.44,shut=true,paw=6,drip=2},
    {0,7,0,-1,10,.57,shut=true,paw=6,drip=3},
    {0,7,0,-1,10,.57,shut=true,paw=6,drip=3},
  }},
  -- Claws step out, the shell rocks onto them. Strike at 700 ms.
  {"attack",100,{
    {0,0,0,0,0,0},{-1,-1,.05,-2,0,.05,lift=2},
    {-2,0,.11,-5,2,.13,lift=4,paw=3,tail=.1},
    {-3,1,.16,-7,4,.22,paw=5,tail=.13},
    {-4,2,.2,-8,6,.35,paw=5,tail=.16},
    {-4,2,.22,-7,7,.65,paw=5,tail=.16},
    {1,2,.18,2,7,1.05,paw=5,drip=1},
    {6,1,.12,11,6,1.42,paw=5,tail=-.11,drip=3},
    {5,2,.09,10,7,1.36,paw=5,tail=-.08,drip=3},
    {3,2,.04,6,5,.85,paw=5,drip=2},
    {1,0,-.03,2,0,.26,paw=2,lift=2,drip=1},
    {0,-1,-.03,0,-2,-.03},
  }}
}
local frame=0
for _,clip in ipairs(clips) do
  local name,ms,poses=table.unpack(clip)
  local first=frame+1
  for i,key in ipairs(poses) do
    frame=frame+1
    local right,left=s:cel("sunplate",frame),s:cel("sunplate",frame+#poses)
    if name=="turn" and i>3 then right,left=left,right end
    draw(right,key,(name=="patrol" or name=="pursuit") and i)
    for y=0,85 do
      for x=0,107 do left:px(107-x,y,right:get(x,y)) end
    end
    s:duration(frame,ms)
    s:duration(frame+#poses,ms)
  end
  s:tag(name.."_right",first,frame)
  frame=frame+#poses
  s:tag(name.."_left",first+#poses,frame)
end
return s

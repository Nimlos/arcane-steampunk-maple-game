-- Slag Sunplate | N14 Cooling steps. Proposal. Foot anchor (54,72).
-- Slab Fall strikes at 700 ms. The host supplies dust and shadow.
local palette=require("palette")
for _,swatch in ipairs({
  {"groove","#3d1c30"},{"wine","#82233a"},{"clay","#c33725"},
  {"copper","#ff5720"},{"honey","#ff9c32"},{"pollen","#ffda65"},
  {"cream","#fff6be"},{"pine","#2a2339"},{"moss","#583648"},
  {"olive","#a3483a"},{"leaf","#ed7644"},{"lime","#ffcb89"},
  {"glass","#37304c"},{"slate","#535272"},{"sky","#7f8fad"},
  {"glint","#c8dbec"},{"dew","#fffef8"}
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

  -- Glass flakes shear off along the red-hot seams between basalt scutes.
  p,l=brush(x,y,k[3])
  p("outline",-33,0,-30,-9,-24,-20,-14,-27,-4,-30,9,-29,19,-24,27,-14,31,-1,23,5,8,9,-12,8,-26,5)
  p("groove",-31,-1,-29,-9,-23,-19,-13,-26,-4,-29,8,-28,18,-23,26,-13,29,-1,20,4,6,7,-12,7,-26,4)
  local function scute(a,b,r,t)
    p("wine",a-r,b,a-4,b-t+2,a+3,b-t,a+r,b-1,a+r-2,b+6,a-3,b+9,a-r,b+5)
    p("pine",a-r,b-2,a-4,b-t,a+3,b-t-2,a+r,b-1,a+r-2,b+5,a-3,b+7,a-r,b+4)
    p("glass",a-r+1,b-2,a-4,b-t+1,a+3,b-t,a+r-2,b-1,a,b+4,a-r+1,b+3)
    p("slate",a-r+1,b-2,a-4,b-t+1,a+3,b-t,a+1,b-4,a-6,b+2)
    p("sky",a-r+1,b-2,a-4,b-t+1,a,b-t,a-3,b-4)
    l("glint",a-r+1,b-2,a-4,b-t+1,a+2,b-t)
    l("cream",a-4,b-t+1,a-2,b-t)
    l("copper",a-r,b+5,a-3,b+8,a+2,b+7)
    l("honey",a-r+2,b+6,a-3,b+8)
    l("clay",a-3,b+7,a-3,b+4,a,b+1)
    if r>=9 then
      l("copper",a-3,b+5,a-3,b+3,a-6,b+1)
      l("honey",a-3,b+4,a-3,b+3)
      l("slate",a+1,b-2,a+3,b-4,a+4,b-4)
      l("sky",a-3,b-1,a-2,b-2)
    end
  end
  scute(-12,-19,10,9)
  scute(4,-22,11,13)
  scute(18,-16,8,9)
  scute(-21,-9,9,10)
  scute(-5,-10,11,11)
  scute(13,-9,10,8)
  scute(24,-6,6,6)
  p("wine",-33,0,-30,-7,-17,-4,2,-2,18,-3,28,-7,31,-1,18,6,2,8,-14,7,-27,4)
  for _,v in ipairs({{-31,-4,-3},{-22,-2,-1},{-12,0,0},{-1,1,1},{10,1,2},{20,-1,3}}) do
    local a,b,t=table.unpack(v)
    p("pine",a,b,a+9,b-t,a+8,b-t+5,a+4,b+6,a,b+3)
    p("slate",a,b,a+9,b-t,a+6,b-t+2,a+1,b+2)
    l("copper",a,b-1,a+7,b-round(t*.75)-1)
    l("pollen",a,b-1,a+4,b-round(t*.5)-1)
  end

  -- A folded throat allows the brow to reach well past the leading foot.
  local hx,hy=76+k[4],46+k[5]
  local root=x+16
  p,l=brush(root,y)
  local reach,rise=hx-root,hy-y
  p("outline",-3,-3,reach,-7+rise,reach+8,rise+7,reach,rise+14,6,14,-4,9)
  p("olive",-2,-2,reach,-6+rise,reach+6,rise+7,reach,rise+13,6,13,-3,8)
  p("lime",0,3,reach-6,rise+5,reach+2,rise+11,reach-1,rise+13,7,12)
  l("cream",3,6,reach-4,rise+8,reach,rise+10)
  l("skin_d",6,10,reach-5,rise+11)
  p,l=brush(hx,hy)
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

  -- One broad obsidian wedge hinges just behind the eye.
  p,l=brush(hx-6,hy-7,k[6])
  -- The far cutting edge swings into view as the plate pitches forward.
  local edge=k.edge or 0
  if edge>0 then
    p("outline",28,-6,31+edge,-1,31,6,26,1)
    p("slate",28,-4,30+edge,-1,30,4,27,1)
    l("copper",30,3,30+edge,-1)
    l("pollen",29+edge,0,30+edge,-1)
  end
  p("outline",-9,-9,-3,-7,5,-12,16,-11,28,-7,31,-1,31,6,23,5,12,1,6,2,1,5,-7,7,-4,0)
  p("pine",-7,-8,-2,-5,5,-11,16,-10,27,-6,30,-1,30,5,24,4,12,0,6,1,1,4,-5,5,-3,0)
  p("glass",-4,-4,6,-10,16,-9,26,-6,29,-1,22,1,12,-2,5,-1,-3,3)
  p("slate",-2,-5,5,-10,16,-9,25,-6,13,-6,1,0,-3,1)
  p("sky",-2,-5,6,-10,15,-9,8,-7,0,-3)
  l("glint",-3,-5,5,-11,15,-10,22,-8)
  l("cream",2,-9,5,-11,9,-11)
  p("wine",0,2,8,-4,15,-4,22,-1,28,0,30,4,24,3,15,-1,7,-1)
  l("copper",-3,3,6,-3,13,-4,23,1,28,2,30,4)
  l("pollen",-2,2,6,-3,12,-4)
  l("copper",16,-3,17,-6,22,-8)
  l("sky",21,-4,24,-5,27,-4)
  l("glint",26,-5,28,-3)
  l("slate",2,3,4,1)
  c:outline("outline")
end
-- Shell shift, rise and pitch, neck reach, head drop, brow angle in radians.
local clips={
  {"idle",150,{
    {0,0,0,0,0,0},{0,-1,0,0,-1,-.04,tail=.04},
    {0,-2,-.03,1,-3,-.08,tail=.1},{0,-2,-.03,2,-4,-.08,tail=.13},
    {0,-1,0,2,-3,-.06,tail=.1,tail=-.02},{0,0,.03,1,-1,0,tail=.04,tail=-.06},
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
    {2,2,0,3,3,.14,tail=-.09},{2,0,.02,3,4,.18},
    {1,-3,.05,3,2,.23,tail=.08},{1,-2,.1,3,3,.24,tail=.16},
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
    {1,6,.08,-1,9,.54,shut=true,paw=6,tail=-.06},
    {0,5,.01,-2,8,.44,shut=true,paw=6,tail=-.02},
    {0,6,0,-1,9,.57,shut=true,paw=6,tail=0},
    {0,6,0,-1,9,.57,shut=true,paw=6,tail=0},
  }},
  -- The front feet brace as the plate lifts. A long hold precedes the slam.
  {"attack",100,{
    {0,0,0,0,0,0},{-1,1,.04,-2,1,.12,lift=2},
    {-2,-1,-.08,-3,-1,-.35,lift=4,paw=3,tail=-.08},
    {-3,-3,-.17,-2,-4,-.92,paw=4,lift=6,tail=-.12},
    {-3,-4,-.21,1,-5,-1.23,paw=5,lift=8,tail=-.16},
    {-3,-4,-.23,2,-5,-1.27,paw=6,lift=8,tail=-.17},
    {1,-2,-.12,4,-4,-.30,paw=6,lift=5,tail=-.05},
    {6,3,.18,13,2,.99,edge=4,paw=7,tail=.21,shut=true},
    {5,3,.16,12,2,.99,edge=4,paw=7,tail=.26,shut=true},
    {3,2,.08,5,4,.5,edge=2,paw=7,tail=.14},
    {1,0,-.03,3,1,.17,paw=3,lift=3,tail=.03},
    {0,-1,-.03,0,-1,-.03},
  }}
}
local frame=0
for _,clip in ipairs(clips) do
  local name,ms,poses=table.unpack(clip)
  local first=frame+1
  for i,key in ipairs(poses) do
    frame=frame+1
    local right,left=s:cel("slag-sunplate",frame),s:cel("slag-sunplate",frame+#poses)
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

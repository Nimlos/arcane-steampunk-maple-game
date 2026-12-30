-- Lake Keelwing, N10. Proposed side view, 112 × 100, rose and petrol blue.
-- Host carries the (56,62) belly anchor 28 px above the shore.
-- The shell centre sits at (26,11) in the head plane, through attack pose 7.
local palette = require("palette")
for _,swatch in ipairs({
  {"midnight","#182040"},{"navy","#243563"},{"blue","#31638c"},{"ice","#6e9cc9"},
  {"shoal","#103558"},{"kelp","#09577a"},{"sea","#0e8cb3"},{"foam","#85f6f7"},
  {"sky","#8796b7"},{"pearl","#cfdfde"},{"cream","#fff2cb"},{"white","#fffef4"},
  {"wine","#7c3457"},{"berry","#bf4563"},{"rose","#f77183"},{"blush","#ffbfac"},
  {"russet","#923647"},{"red","#e85329"},{"orange","#ff8520"},{"gold","#ffd34e"},
  {"chestnut","#a14128"},
}) do palette[#palette+1]=swatch end
local s=px.sprite{w=112,h=100,palette=palette}
local function round(x) return math.floor(x+.5) end
-- Wrist, outer primary and short secondary positions in the shoulder plane.
local wings={
  fan={-4,-20,-34,-32,-34,-7},
  sail={-6,-13,-43,-21,-31,-2},
  level={-8,-7,-43,-9,-30,3},
  drive={-5,10,-41,18,-28,3},
  low={0,20,-28,30,-27,9},
  deep={3,21,-18,35,-24,8},
  scoop={-7,14,-28,26,-27,4},
  draw={-10,6,-34,11,-25,-4},
  rise={-10,-13,-36,-13,-27,-2},
  tuck={-9,-8,-38,-5,-22,5},
  rest={-9,-5,-32,1,-21,8},
  high={-6,-21,-29,-39,-35,-11},
}
local function bird(c,face,k,carrying)
  local tilt=math.rad(k.tilt or 0)
  local cos,sin=math.cos(tilt),math.sin(tilt)
  local function pen(x,y,angle)
    local a=math.rad(angle or 0)
    local u,v=math.cos(a),math.sin(a)
    local function points(...)
      local args,out={...},{}
      for i=1,#args,2 do
        local X=x+args[i]*u-args[i+1]*v
        local Y=y+args[i]*v+args[i+1]*u
        out[#out+1]={56+face*round((X*cos-Y*sin)*(k.bank or 1)),48+k[2]+round(X*sin+Y*cos)}
      end
      return out
    end
    return function(col,...) c:poly(points(...),col) end,
      function(col,...) c:path(points(...),col) end, points
  end
  local p,l=pen(0,0)
  -- Forked rudder with independent trim in turns.
  local t,r=pen(-16,-1,k[3])
  t("midnight",2,-3,-12,-6,-33,-9,-27,-3,-17,0,-30,5,-35,9,-19,8,-3,4)
  t("blue",0,-2,-29,-8,-24,-4,-11,-1)
  t("navy",-2,0,-29,7,-14,6,-6,4)
  r("ice",-29,-8,-17,-6,-10,-4)
  r("sea",-29,6,-15,2,-10,2)
  t("rose",-18,-5,-11,-4,-10,-1,-15,-2)
  t("cream",-25,-6,-20,-6,-17,-3,-21,-4)
  t("pearl",-25,6,-20,4,-18,6,-23,7)
  local function wing(far)
    local x,y,tx,ty,bx,by=table.unpack(wings[k[1]])
    if far then
      x,y,tx,ty,bx,by=x+11,y*.82,tx+12,ty*1.12,bx+10,by*.9
    end
    local mid=far and "navy" or "blue"
    local glint=far and "blue" or "ice"
    local stripe=far and "sky" or "cream"
    local edge=far and "wine" or "berry"
    local top=far and "berry" or "rose"
    local flip=ty>3 and -1 or 1
    -- Close the fan from the trailing edge so each quill shades its neighbour.
    p("midnight",3,1,x,y,tx,ty,bx,by,-13,1)
    for i=6,0,-1 do
      local f=i/6
      local bend=math.sin(math.pi*f)
      local ax,ay=x*(1-f)-12*f,y*(1-f)
      local ex,ey=tx*(1-f)+bx*f-8*bend,ty*(1-f)+by*f-3*bend*flip
      local dx,dy=ex-ax,ey-ay
      local h=math.sqrt(dx*dx+dy*dy)
      local nx,ny=-dy/h*flip,dx/h*flip
      local function vane(col,d,w,z)
        p(col,ax+dx*d+nx*w,ay+dy*d+ny*w,
          ax+dx*z+nx*w*.6,ay+dy*z+ny*w*.6,
          ex,ey,ax+dx*z-nx*w*.5,ay+dy*z-ny*w*.5,
          ax+dx*d-nx*w,ay+dy*d-ny*w)
      end
      vane("midnight",0,4,.72)
      vane(far and "midnight" or "navy",0,3,.65)
      l(mid,ax,ay,ax+dx*.8,ay+dy*.8)
      p(stripe,ax+dx*.27+nx*3,ay+dy*.27+ny*3,
        ax+dx*.48+nx*2,ay+dy*.48+ny*2,ax+dx*.52-nx*3,ay+dy*.52-ny*3,
        ax+dx*.29-nx*3,ay+dy*.29-ny*3)
      p(far and "wine" or "rose",ax+dx*.5+nx*2,ay+dy*.5+ny*2,
        ax+dx*.76,ay+dy*.76,ax+dx*.53-nx*2,ay+dy*.53-ny*2)
      l(glint,ex,ey,ex-dx*.18+nx,ey-dy*.18+ny)
    end
    p("midnight",4,1,5,y*.45,x+2,y,x-5,y-2*flip,x-9,y*.67,-17,y*.4,-16,1,-7,4)
    p(edge,3,0,4,y*.45,x+1,y,x-4,y,x-8,y*.65,-15,y*.4,-13,0,-6,2)
    p(top,1,0,3,y*.44,x,y,x-4,y,x-5,y*.7,-8,y*.5,-4,y*.45,-7,y*.23)
    l(far and "rose" or "blush",2,y*.52,x,y,x-4,y)
    for i=1,3 do
      local X,Y=x+(1-x)*i/4,y*(1-i/4)
      l(far and "berry" or "cream",X-3,Y,X-6,Y-2*flip)
    end
  end
  wing(true)
  -- Trailing feet.
  for i=0,1 do
    local a,b=pen(-6+i*7,8-i,k.foot or 0)
    a("russet",0,-3,-2,2,-10,4,-6,5,-8,7,-1,5,2,1)
    b(i==0 and "orange" or "red",-6,5,-1,3,1,0)
  end
  p("midnight",-26,-1,-15,-9,0,-13,14,-11,22,-6,22,1,18,8,10,12,2,13,-8,11,-17,6)
  p("shoal",-24,-1,-12,-8,3,-12,16,-7,8,7,-6,9,-15,4)
  p("kelp",-21,-1,-12,-7,0,-10,9,-6,-7,3)
  l("sea",-22,-1,-14,-6,-10,-7)
  p("sky",-16,3,-6,3,8,-6,22,-6,21,2,17,8,10,11,2,12,-7,10)
  p("pearl",-9,4,0,4,13,-7,22,-5,19,4,13,9,6,10,-3,8)
  p("white",0,3,9,-7,22,-5,18,3,12,7,5,7)
  l("sky",5,8,8,9,10,8)
  wing(false)
  local hx,hy=17+(k.reach or 0),-9+(k.nod or 0)
  local h,d,headPoints=pen(hx,hy,k.pitch)
  -- A flexible root keeps the twin plumes streaming as the bill swings up.
  local z=k.crest or 0
  local a,b=pen(hx-4,hy-8,z)
  a("midnight",6,1,-1,-6,-10,-12,-23,-15,-36,-15,-24,-10,-15,-5,-4,1)
  a("kelp",3,0,-1,-5,-11,-11,-23,-14,-32,-14,-23,-11,-14,-6,-4,0)
  a("sea",-2,-4,-14,-10,-29,-14,-20,-13,-10,-10)
  b("foam",-29,-14,-19,-13,-12,-11,-8,-9)
  a("rose",-29,-14,-23,-14,-18,-10,-23,-11)
  b("blush",-29,-14,-23,-14)
  a("midnight",0,2,-9,-5,-20,-7,-37,-5,-27,-3,-19,0,-7,4)
  a("berry",-2,2,-10,-4,-20,-6,-32,-5,-24,-3,-18,0,-8,3)
  a("rose",-6,0,-12,-4,-19,-6,-30,-5,-22,-3,-17,-3)
  b("cream",-30,-5,-21,-6,-14,-5)
  h("midnight",-13,-3,-9,-10,-4,-13,4,-13,9,-10,12,-5,12,3,8,10,2,13,-4,12,-8,10,-6,8,-14,8,-10,4,-16,4)
  h("kelp",-12,-3,-8,-9,-3,-12,4,-12,9,-9,11,-4,4,-5,-4,-3,-12,2)
  h("sea",-11,-4,-7,-9,-3,-12,4,-12,8,-9,4,-9,0,-7,-7,-6)
  d("foam",-8,-8,-4,-11,1,-12,4,-12)
  h("pearl",-11,6,-4,1,7,-6,11,-4,11,3,7,10,2,12,-3,11,-7,8,-3,6)
  h("white",-6,5,4,0,9,-6,11,-4,10,5,6,9,1,10,-4,8,-1,6)
  d("foam",-3,-11,0,-11)
  d("white",-5,-10,-3,-10)
  h("rose",-8,5,-4,2,1,5,-3,6)
  d("cream",-6,4,-4,3,-2,4)
  -- Golden eye under the swept white brow.
  h("midnight",-11,-3,-5,-5,3,-6,9,-4,9,1,6,4,1,4,-2,1,-2,-1)
  h("cream",-12,-4,-5,-8,0,-8,7,-5,2,-5,-3,-6)
  h("gold",0,-3,4,-3,7,-2,7,1,5,3,2,3,0,1)
  if k.shut then
    h("midnight",-1,-4,7,-4,7,3,0,3)
    d("cream",0,1,3,-1,6,1)
  else
    h("outline",3,-2,6,-2,6,1,4,2,2,1,2,-1)
    d("white",2,-2,3,-2,3,-1,2,-1)
    d("orange",1,1,3,3,5,3)
  end
  -- Down-curved bill with a bright cutting edge.
  local j=k.jaw or 3
  h("russet",8,1,17,4+j,25,10+j,19,9+j,12,7+j,8,5)
  d("orange",9,4,14,6+j,22,9+j)
  if carrying then
    -- The round shell keeps its profile as the bill foreshortens in a turn.
    local x,y=table.unpack(headPoints(26,11)[1])
    c:circle(x,y,5,"cream",true)
    c:path({{x-4,y+2},{x-2,y+4},{x+2,y+4},{x+4,y+2},{x+4,y}},"blush")
    c:path({{x-face,y+5},{x-3*face,y+3},{x-3*face,y},
      {x-face,y-2},{x+face,y-2},{x+3*face,y},{x+3*face,y+1},
      {x+face,y+3},{x-face,y+2},{x-face,y},{x+face,y}},"chestnut")
    c:line(x-3,y-2,x-1,y-4,"white")
  end
  h("midnight",8,2,10,-4,16,-4,23,-1,29,5,31,11,25,7,17,4,11,4)
  h("red",9,2,11,-3,16,-3,23,0,28,5,30,10,25,6,17,3,11,3)
  h("orange",10,1,12,-3,16,-3,22,0,27,5,22,3,15,1)
  d("gold",11,0,12,-3,16,-3,22,0,25,3)
  d("cream",12,-2,15,-3,17,-2)
  d("russet",13,0,15,0)
  c:outline("outline")
end
-- Each key sets wing pose, shoulder height, then rudder trim in degrees.
local clips={
  {"idle",150,{
    {"high",0,0},{"fan",1,-4,nod=1},{"level",0,-9,nod=1,pitch=4},
    {"low",-2,-7,pitch=6,crest=2},{"deep",-3,0,nod=1,pitch=6,crest=3},
    {"scoop",-3,6,nod=2,shut=true,crest=2},{"draw",-2,9,nod=1},{"rise",-1,6},
  }},
  {"patrol",100,{
    {"fan",1,-2},{"sail",1,-5},{"level",0,-7},{"low",-1,-4},
    {"draw",-2,1},{"rise",-2,4},{"sail",-1,5},{"sail",0,2},
  }},
  {"turn",100,{
    {"sail",0,0},{"low",-1,-12,bank=.88,pitch=9},
    {"fan",-2,-28,bank=.59,reach=-5,pitch=14},
    {"fan",-2,-26,bank=.59,reach=-4,pitch=10},
    {"level",-1,-11,bank=.86,pitch=5},{"sail",0,-4},
  }},
  {"pursuit",50,{
    {"high",1,-3},{"sail",1,-6},{"drive",0,-7},{"deep",-1,-5},
    {"low",-2,-2},{"draw",-2,1},{"rise",-1,4},{"fan",0,1},
  }},
  {"hurt",50,{
    {"draw",0,-4,shut=true,reach=-2},{"level",-1,9,shut=true,reach=-5,jaw=5,tilt=-12},
    {"fan",-1,14,shut=true,reach=-4,jaw=4,tilt=-10},{"sail",0,8,reach=-2,tilt=-5},{"drive",1,2},
  }},
  {"defeat",100,{
    {"level",0,6,tilt=-9,jaw=4},{"fan",0,4,tilt=-6,jaw=2},
    {"sail",0,-3,tilt=6,nod=1},{"rise",0,2,tilt=14,nod=2},
    {"tuck",0,4,tilt=10,nod=4},{"rest",0,3,nod=8,pitch=4},
    {"rest",-1,0,nod=6},{"rest",-1,0,nod=6},
  }},
  -- Shell Drop. Cock the bill while the crest flattens against the nape.
  -- On the second downstroke the neck snaps forward, releasing at 700 ms.
  {"attack",100,{
    {"sail",0,-3,pitch=-6,reach=-1,crest=-2},
    {"level",1,-6,pitch=-18,nod=-1,reach=-2,crest=-6},
    {"drive",0,-8,pitch=-33,nod=-2,reach=-3,crest=-10},
    {"low",-2,-3,pitch=-46,nod=-3,reach=-4,crest=-18},
    {"draw",-2,3,pitch=-51,nod=-4,reach=-4,crest=-23},
    {"rise",-1,7,pitch=-54,nod=-4,reach=-4,crest=-25},
    {"high",0,10,pitch=-34,nod=-2,reach=0,crest=-24},
    {"drive",0,7,pitch=-7,reach=4,jaw=10,crest=-12},
    {"deep",-2,3,pitch=6,reach=3,nod=1,jaw=8,crest=6},
    {"scoop",-3,-2,pitch=9,reach=2,nod=2,jaw=4,crest=11},
    {"draw",-2,-5,pitch=5,shut=true,nod=1,jaw=1,crest=6},
    {"rise",-1,-3,jaw=0,crest=2},
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local tag,ms,keys=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local start=frame+1
    for i,k in ipairs(keys) do
      if tag=="patrol" then k.pitch,k.crest=6,3 end
      if tag=="pursuit" then k.reach,k.pitch,k.crest=3,7,7 end
      if tag=="defeat" then k.shut,k.foot,k.jaw=true,26,0 end
      local face=tag=="turn" and i>3 and -dir or dir
      frame=frame+1
      local carrying=tag~="defeat" and (tag~="attack" or i<=7)
      bird(s:cel("bird",frame),face,k,carrying)
      s:duration(frame,ms)
    end
    s:tag(tag..(dir==1 and "_right" or "_left"),start,frame)
  end
end
return s

-- Frost Keelwing, N03. Winter diver study based on the N01 Keelwing.
-- The host moves the belly anchor (56,62) through Split Wake and the fall.
-- With 28 px of lift, lower by 20 px for the strike. At tick 42 the
-- bill reaches (100,70) right or (12,70) left. Remove lift by defeat pose 6.
local palette = require("palette")
for _,swatch in ipairs({
  {"midnight","#191b43"},{"navy","#292d75"},{"blue","#4956a7"},{"ice","#8599ef"},
  {"shoal","#233568"},{"kelp","#296da0"},{"sea","#51ccd0"},{"foam","#adffec"},
  {"sky","#8a9ccf"},{"pearl","#c9e1fa"},{"cream","#fff2cb"},{"white","#fffef4"},
  {"russet","#923647"},{"red","#e85329"},{"orange","#ff8520"},{"gold","#ffd34e"},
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
  high={-5,-24,-27,-41,-36,-8},
  cup={2,-25,-14,-39,-31,-11},
  catch={3,-23,-10,-33,-29,-10},
  blade={-6,-12,-47,-14,-32,-3},
  brake={3,17,-17,32,-26,9},
}
local function bird(c,face,k)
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
      function(col,...) c:path(points(...),col) end
  end
  local p,l=pen(0,0)
  -- The fork parts into two scythe-shaped plumes. A shorter centre
  -- pair stays close to the rump while the long tips flex behind.
  local t,r=pen(-16,-1,k[3])
  local wave=k.wave or 0
  t("midnight",2,-4,-12,-6,-26,-1,-17,0,-23,5,-12,4,0,4)
  t("ice",-5,-3,-12,-5,-22,-2,-12,-1)
  for _,side in ipairs({1,-1}) do
    local h=side*10+wave
    local b=side*3
    t("midnight",2,0,-10,b*2,-25,b*2,-36,h,-31,h-b*2,-19,b*.3,-7,-b,1,-b)
    t("blue",0,0,-12,b*1.6,-25,b*1.7,-34,h,-28,h-b*1.8,-18,b*.6,-11,0)
    t("sea",-9,b,-19,b*1.6,-28,h-b,-20,b*.8)
    t("pearl",-22,b*1.8,-35,h,-30,h-b*1.5,-25,h-b*1.5)
    r("white",-34,h,-26,b*1.8,-21,b*1.8)
    r("foam",-22,b*1.3,-17,b,-14,b)
  end
  local function wing(far)
    local x,y,tx,ty,bx,by=table.unpack(wings[k[1]])
    if far then
      x,y,tx,ty,bx,by=x+11,y*.82,tx+17,ty*1.02,bx+10,by*.9
    end
    local mid=far and "navy" or "blue"
    local glint=far and "blue" or "ice"
    local stripe=far and "sky" or "white"
    local edge=far and "shoal" or "kelp"
    local top=far and "kelp" or "sea"
    local flip=ty>3 and -1 or 1
    -- Close the fan from the trailing edge so each quill shades its neighbour.
    p("midnight",3,1,x,y,tx,ty,bx,by,-13,1)
    for i=5,0,-1 do
      local f=i/5
      local bend=math.sin(math.pi*f)
      local ax,ay=x*(1-f)-12*f,y*(1-f)
      local ex,ey=tx*(1-f)+bx*f-9*bend,ty*(1-f)+by*f-3*bend*flip
      local dx,dy=ex-ax,ey-ay
      local h=math.sqrt(dx*dx+dy*dy)
      local nx,ny=-dy/h*flip,dx/h*flip
      -- A curved shaft turns up into the pale outer edge.
      local function vane(col,...)
        local a,pts={...},{}
        for j=1,#a,2 do
          local d=a[j]
          local w=a[j+1]+7*d*(1-d)
          pts[j],pts[j+1]=ax+dx*d+nx*w,ay+dy*d+ny*w
        end
        p(col,table.unpack(pts))
      end
      vane("midnight",0,5,.54,4,.81,2,1,0,.72,-3,.4,-5,0,-4)
      vane(mid,0,4,.5,3,.8,1,.96,0,.63,-2,.25,-4,0,-3)
      vane(far and "midnight" or "navy",0,0,.46,0,.87,-1,.58,-2,.24,-3,0,-3)
      vane(glint,.19,2,.56,2,.84,0,.5,1)
      vane(stripe,.39,3,.58,3,1,0,.68,0,.6,1)
      vane(far and "blue" or "sea",.18,-2,.36,-1,.42,1,.27,0)
    end
    p("midnight",4,1,5,y*.45,x+2,y,x-5,y-2*flip,x-9,y*.67,-17,y*.4,-16,1,-7,4)
    p(edge,3,0,4,y*.45,x+1,y,x-4,y,x-8,y*.65,-15,y*.4,-13,0,-6,2)
    p(top,1,0,3,y*.44,x,y,x-4,y,x-5,y*.7,-8,y*.5,-4,y*.45,-7,y*.23)
    l(far and "sea" or "foam",2,y*.52,x,y,x-4,y)
    for i=1,3 do
      local X,Y=x+(1-x)*i/4,y*(1-i/4)
      l(far and "kelp" or "foam",X-3,Y,X-6,Y-2*flip)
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
  local h,d=pen(17+(k.reach or 0),-9+(k.nod or 0),k.pitch)
  -- Twin streaming crown feathers.
  local z=k.crest or 0
  h("midnight",4,-7,-4,-18,-6-z,-29+z,-10,-17,-5,-9)
  h("sea",1,-9,-5,-17,-6-z,-25+z,-8,-16,-4,-10)
  d("foam",-6-z,-27+z,-5,-18,-2,-14)
  d("white",-6-z,-27+z,-7,-20,-7,-18)
  h("midnight",-2,-7,-10,-16,-18-z,-23+z,-17,-12,-8,-6)
  h("kelp",-4,-8,-12,-15,-16-z,-21+z,-15,-13,-10,-9)
  d("foam",-16-z,-21+z,-11,-15,-7,-12)
  h("midnight",-13,-3,-9,-10,-4,-13,4,-13,9,-10,12,-5,12,3,8,10,2,13,-4,12,-8,10,-6,8,-14,8,-10,4,-16,4)
  h("kelp",-12,-3,-8,-9,-3,-12,4,-12,9,-9,11,-4,4,-5,-4,-3,-12,2)
  h("sea",-11,-4,-7,-9,-3,-12,4,-12,8,-9,4,-9,0,-7,-7,-6)
  d("foam",-8,-8,-4,-11,1,-12,4,-12)
  h("pearl",-11,6,-4,1,7,-6,11,-4,11,3,7,10,2,12,-3,11,-7,8,-3,6)
  h("white",-6,5,4,0,9,-6,11,-4,10,5,6,9,1,10,-4,8,-1,6)
  -- Three points of windblown cheek down frame the dark mask.
  h("midnight",-2,1,-13,-2,-20,-5,-17,1,-12,3,-18,3,-12,8,-14,10,-7,11,0,8)
  h("sky",-1,3,-18,-3,-15,1,-9,4,-16,4,-9,8,-12,9,-6,10,1,7)
  h("pearl",1,2,-18,-3,-13,1,-7,4,-15,4,-9,7,-4,7,-9,9,-4,9,1,7)
  h("white",2,4,-17,-3,-12,0,-6,1,-1,3,-5,5,-13,4,-7,6,-3,6,-6,8,2,7)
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
  local j=k.jaw or 0
  h("russet",8,1,17,4+j,26,8+j,19,8+j,12,7+j,8,5)
  d("orange",9,4,14,6+j,20,7+j)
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
    {"high",0,0},{"fan",1,-3,nod=1,wave=1},{"sail",1,-7,nod=2,wave=3,pitch=4},
    {"drive",0,-6,nod=1,wave=2,pitch=9,crest=2},{"deep",-2,-1,pitch=8,crest=3},
    {"scoop",-3,6,pitch=6,shut=true,crest=2,wave=-2},{"draw",-2,8,nod=1,wave=-3},
    {"rise",-1,4,wave=-1},
  }},
  -- One shallow stroke into a long, level glide.
  {"patrol",100,{
    {"sail",0,-2,wave=2},{"level",1,-4,nod=1,wave=3},{"drive",0,-5,nod=1,wave=2},
    {"low",-2,0},{"draw",-2,6,wave=-2},{"rise",-1,7,wave=-3},
    {"sail",0,4,wave=-2},{"blade",0,1},
  }},
  {"turn",100,{
    {"blade",0,1},{"fan",-1,-9,bank=.86,pitch=11},
    {"cup",-2,-20,bank=.52,reach=-4,pitch=14,wave=3},
    {"catch",-2,-23,bank=.52,reach=-4,pitch=9,wave=2},
    {"drive",-1,-12,bank=.85,pitch=4},{"draw",0,-3},
  }},
  {"pursuit",50,{
    {"fan",0,-3},{"sail",1,-7,wave=2},{"drive",0,-8,wave=4},
    {"low",-1,-4,wave=2},{"brake",-2,1},{"scoop",-2,5,wave=-2},
    {"rise",-1,7,wave=-3},{"high",0,2,wave=-1},
  }},
  {"hurt",50,{
    {"blade",0,-7,shut=true,reach=-3},{"drive",-1,6,shut=true,reach=-5,jaw=5,tilt=-14},
    {"cup",-2,12,shut=true,reach=-4,jaw=4,tilt=-12,wave=-4},
    {"fan",-1,9,reach=-2,tilt=-7,wave=-2},{"sail",0,4,tilt=-3},
  }},
  {"defeat",100,{
    {"drive",0,3,tilt=-11,jaw=4},{"cup",0,4,tilt=-7,jaw=2,wave=3},
    {"fan",0,-4,tilt=4,nod=1,wave=2},{"sail",0,-1,tilt=9,nod=2},
    {"tuck",0,4,tilt=6,nod=3,wave=-2},{"rest",-1,2,nod=8,pitch=4,wave=-3,crest=4},
    {"rest",-1,0,nod=6,crest=3},{"rest",-1,0,nod=6,crest=3},
  }},
  -- Split Wake. Cup air, sweep the wings back and trail the bill
  -- through the surface at 700 ms. Flare to lift clear of the spray.
  {"attack",100,{
    {"sail",0,0,pitch=7},{"fan",1,-5,tilt=-3,reach=-2,wave=3},
    {"high",1,-8,tilt=-6,reach=-3,jaw=3,wave=4},
    {"cup",0,-7,tilt=-9,reach=-4,jaw=5,wave=2},
    {"catch",0,-4,tilt=-9,reach=-4,jaw=5,pitch=9},
    {"drive",-2,3,tilt=2,pitch=12,crest=4,wave=-3},
    {"level",-1,3,tilt=5,pitch=17,reach=2,nod=2,crest=6,wave=-3},
    {"blade",0,-3,tilt=3,pitch=24,reach=4,nod=5,crest=9},
    {"blade",0,-4,tilt=1,pitch=18,reach=4,nod=3,crest=8,wave=3},
    {"sail",0,3,tilt=-4,pitch=9,reach=2,crest=6,wave=3},
    {"fan",-1,9,tilt=-8,pitch=4,crest=3,wave=-1},
    {"high",-1,5,tilt=-3,wave=-2},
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
      if tag=="defeat" then k.shut,k.foot=true,26 end
      local face=tag=="turn" and i>3 and -dir or dir
      frame=frame+1
      bird(s:cel("bird",frame),face,k)
      s:duration(frame,ms)
    end
    s:tag(tag..(dir==1 and "_right" or "_left"),start,frame)
  end
end
return s

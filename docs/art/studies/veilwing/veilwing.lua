-- Veilwing, N08 cliff study. Side elevation, blue flight feathers and two
-- orange streamers. The host moves the breast (64,60) along the flight path.
local palette = require("palette")
for _,swatch in ipairs({
  {"night","#242448"},{"ink","#303671"},{"indigo","#4352a0"},{"iris","#677cd7"},
  {"pool","#126183"},{"surf","#18b4be"},{"mist","#7ef4dc"},
  {"umber","#873441"},{"rust","#ce4e2c"},{"orange","#ff8735"},
  {"sun","#ffcb40"},{"milk","#fff8d7"},{"down","#e8d8ba"},{"ash","#ad96a1"},
}) do palette[#palette+1]=swatch end
local s = px.sprite{w=128,h=112,palette=palette}
local round = function(x) return math.floor(x+.5) end

-- Wrist, longest primary, trailing edge, and the bow of the leading edge.
local wings={
  high={1,-30,-16,-52,-31,-14,5},
  push={1,-25,-30,-42,-32,-10,5},
  level={-3,-8,-46,-10,-28,3,2},
  low={1,13,-37,24,-28,6,-3},
  deep={3,17,-20,38,-27,9,-4},
  bend={-5,10,-29,32,-26,5,-2},
  fold={-7,-3,-35,12,-24,3,2},
  lift={-5,-17,-39,-9,-28,-1,4},
  glide={-3,-14,-47,-21,-32,-3,3},
  float={-2,-15,-46,-24,-32,-4,3},
  bank={1,-23,-36,-34,-32,-8,5},
}
local function draw(c,face,k)
  local reach, pitch, wave = k.reach or 0, k.pitch or 0, k[3] or 0
  local dx,dy = k.dx or 0,k[2]
  local function points(...)
    local a,pts={...},{}
    for i=1,#a,2 do
      pts[#pts+1]={64+face*round(dx+a[i]*(k.bank or 1)),60+round(dy+a[i+1])}
    end
    return pts
  end
  local function p(col,...) c:poly(points(...),col) end
  local function l(col,...) c:path(points(...),col) end

  -- A pair of independently lagging vanes. The root follows the rump
  -- immediately. The delayed wave is widest at the free tip.
  for j=1,2 do
    local prev
    for i=0,42-j*3 do
      local t=i/(42-j*3)
      local y=round(2+(j==1 and 4 or 14)*t-pitch*t+
        t*6*math.sin(5*t-wave+j*1.1)+(k.tail or 0)*t*t)
      local x= -16-i
      local r=round(1+1.6*math.sin(t*math.pi)^2+(t>.68 and (1-t)*5 or 0))
      if prev then
        local upper= j==1 and "rust" or "orange"
        p(j==1 and "umber" or "rust",x+1,prev,x, y,x,y+r,x+1,prev+r)
        p(upper,x+1,prev-r+1,x,y-r+1,x,y,x+1,prev)
        if t>.7 and t<.93 then l(j==1 and "orange" or "sun",x+1,prev,x,y) end
      end
      prev=y
    end
  end
  p("night",-10,-4,-27,-4,-35,1,-29,2,-33,6,-21,5,-25,9,-7,4)
  p("indigo",-14,-3,-26,-3,-32,0,-18,0)
  l("surf",-30,4,-21,2,-18,2)

  local function wing(far)
    local x,y,u,v,a,b,bow=table.unpack(wings[k[1]])
    if far then
      x,y,u,v,a,b,bow=x+12,y*.85,u+26,v*.85,a+14,b*.88,bow+2
    end
    local base=far and "night" or "ink"
    local mid=far and "ink" or "indigo"
    local edge=far and "pool" or "surf"
    local bright=far and "surf" or "mist"
    local top=far and "indigo" or "iris"
    local h=far and 8 or 1
    p("night",h,-1,x+bow,y*.68,x,y,u,v,a,b,-12,1)
    -- Fan from the short secondary to the swept, split outer fingers.
    for i=6,0,-1 do
      local t=i/6
      local ax,ay=x*(1-t)-11*t,y*(1-t)-2*t
      local tx=u*(1-t)+a*t-math.sin(math.pi*t)*10
      local ty=v*(1-t)+b*t+(v>0 and 1 or -1)*math.sin(math.pi*t)*4
      local vx,vy=tx-ax,ty-ay
      local length=math.sqrt(vx*vx+vy*vy)
      local side=v>0 and -1 or 1
      local nx,ny=-vy*side/length,vx*side/length
      local function feather(col,from,width,tip)
        local X,Y=ax+vx*from,ay+vy*from
        p(col,X+nx*width,Y+ny*width,
          X+(tx-X)*.55+nx*width*.75,Y+(ty-Y)*.55+ny*width*.75,
          tx+nx*tip,ty+ny*tip,X+(tx-X)*.43-nx*width,Y+(ty-Y)*.43-ny*width,
          X-nx*width,Y-ny*width)
      end
      feather("night",0,4,0)
      feather(base,0,3,0)
      if i<5 then
        feather(edge,.61,2.4,0)
        l(bright,tx,ty,tx-vx*.22+nx,ty-vy*.22+ny)
      end
      l(mid,ax,ay,ax+vx*.5,ay+vy*.5)
    end
    p(base,h+1,-2,x+bow,y*.62,x+1,y,x-9,y*.75,-15,y*.48,-12,1,h-3,4)
    p(mid,h,-4,x+bow,y*.66,x,y,x-6,y*.83,x-6,y*.59,-11,y*.37,-3,-1)
    l(top,h,-4,x+bow,y*.66,x,y,x-4,y)
    -- Two pale chevrons at the shoulder.
    for i=0,2 do
      local X,Y=x+(h-x)*.26-i*5,y*.7+i*(y<0 and 3 or -3)
      l(i==0 and bright or top,X,Y,X-3,Y+(y<0 and -2 or 2))
    end
  end
  wing(true)
  local function foot(far)
    local x= (far and 2 or -6)+reach
    local y=(far and 10 or 11)+math.min(7,reach*.45)
    local gold=far and "orange" or "sun"
    local root=far and 5 or -3
    p("night",root-4,2,root-4,8,x-1,y,x+2,y,root+4,4)
    if reach>=9 then
      -- Extend the legs from a feathered knee and open the outer claws.
      p(far and "ink" or "indigo",root-3,6,root,11,x-4,y-5,root+3,7)
      p(far and "rust" or "orange",x-7,y-6,x-5,y-6,x+2,y-1,x,y+1)
      l(gold,x-5,y-6,x+1,y-1,x+5,y-3,x+8,y-2,x+8,y+1)
      l("milk",x+5,y-3,x+7,y-3,x+8,y-2)
      l(gold,x-1,y,x-5,y,x-6,y+2,x-6,y+4)
      l(gold,x+1,y,x+4,y,x+5,y+2,x+5,y+4)
      return
    end
    l(gold,root,7,x,y,x+4,y-1,x+6,y,x+6,y+2)
    l("rust",x,y+1,x+3,y,x+4,y+1,x+4,y+3)
    l(gold,x-1,y,x-3,y+1,x-3,y+3)
    l("milk",x+2,y-1,x+4,y-1)
  end
  foot(true)
  p("night",-25,1,-17,-6,-5,-9,10,-10,17,-5,16,2,11,8,2,10,-9,7)
  p("ink",-23,1,-11,-7,6,-8,1,7,-13,4)
  p("ash",-14,3,-4,-1,14,-5,15,2,10,8,4,9,-4,8)
  p("down",-4,3,9,-5,16,-4,15,2,11,6,6,7)
  p("milk",1,2,10,-5,15,-3,11,4,7,5)
  for _,q in ipairs({{0,5},{4,3},{6,6},{9,2},{11,4}}) do
    l("umber",q[1]-1,q[2]-1,q[1],q[2])
  end
  foot(false)
  wing(false)

  -- Head is stabilised separately from the shoulder. The rust crest
  -- springs upright in warning, trailing back on the plunge.
  dx,dy=dx+15+(k.neck or 0),dy-7+pitch
  local crest=k.crest or 0
  p("umber",1,-5,-3,-11,-9,-13,-13,-17-crest,-11,-10,-4,-6)
  l("orange",-12,-15-crest,-8,-13,-3,-11,0,-8)
  p("night",-11,-1,-8,-7,-3,-10,3,-10,8,-7,10,-2,9,4,4,9,-1,7,-4,8,-3,5,-11,6,-8,3,-14,3)
  p("indigo",-11,1,-7,-6,-2,-9,3,-9,6,-7,-2,-3,-5,0)
  p("rust",0,-6,-5,-11,-14,-12,-20,-15-crest,-16,-9,-11,-7,-5,-7,-7,-5)
  p("orange",-1,-7,-6,-11,-13,-11,-18,-13-crest,-14,-9,-8,-8)
  l("sun",-17,-12-crest,-13,-11,-8,-11)
  p("ash",-6,-3,-4,-6,1,-7,5,-5,7,-6,9,-3,8,3,4,8,-1,5,-7,4,-4,2)
  p("down",-6,-3,-3,-6,1,-7,5,-5,7,-6,9,-3,7,3,4,6,-2,3,-5,3,-3,1)
  p("milk",-6,-3,-3,-6,1,-7,5,-5,7,-6,8,-4,6,0,4,4,-3,1)
  p("night",-4,-4,3,-3,6,0,5,3,1,3,-1,1,-1,-1)
  if k.shut then
    l("milk",0,1,2,0,4,1)
  else
    p("sun",0,-1,3,-1,5,0,4,2,1,2,0,1)
    l("outline",3,0,3,2,4,1,4,0)
    l("milk",face==1 and 1 or 3,-1,2,-1)
  end
  l("outline",-2,-3,3,-2,6,0)
  local jaw=k.jaw or 0
  p("night",6,1,10,1,10,4+jaw,6,4)
  if jaw>0 then
    p("umber",6,3,10,2,9,3+jaw,7,3+jaw)
    l("rust",6,3,8,3+jaw)
  end
  p("orange",6,3,10,3+jaw,8,4+jaw)
  p("sun",6,1,8,-1,11,0,13,2,13,4,11,6,11,3,7,2)
  l("milk",7,0,9,-1,11,0)
  l("orange",12,3,11,5)
  c:outline("outline")
end
-- Each key sets wing pose, shoulder height and tail phase. A positive
-- pitch lowers the gaze. Ticks start at zero for every clip.
local clips = {
  {"idle",4,{
    {"high",2,0},{"push",2,.6},{"level",1,1.3},{"low",0,1.9},{"deep",-2,2.5},
    {"bend",-3,3.1},{"fold",-3,3.8},{"lift",-2,4.4},{"glide",0,5},{"bank",1,5.7},
  }},
  {"patrol",4,{
    {"high",1,0},{"push",1,.5},{"level",0,1},{"low",-1,1.5},
    {"deep",-2,2},{"bend",-2,2.4},{"fold",-2,2.9},{"lift",-2,3.3},
    {"glide",-1,3.8},{"float",-1,5,pitch=1},{"glide",0,6.4,pitch=2},
    {"glide",1,7.9,pitch=2},{"float",1,9.5,pitch=1},{"bank",1,11.3},
  }},
  {"turn",5,{
    {"glide",0,0},{"bank",-1,1,pitch=1,neck=-2,tail=5,bank=.88},
    {"high",-2,2,pitch=2,neck=-5,tail=20,bank=.66},
    {"high",-2,3,pitch=2,neck=-5,tail=20,bank=.66},
    {"push",-1,4,pitch=1,neck=-2,tail=5,bank=.88},{"glide",0,5},
  }},
  {"pursuit",3,{
    {"high",1,0},{"push",1,.8},{"level",0,1.6},{"low",-1,2.4},
    {"deep",-1,3.2},{"bend",-1,4},{"lift",0,4.8},{"bank",1,5.5},
  }},
  {"hurt",3,{
    {"fold",-1,2,dx=-3,neck=-3,shut=true},
    {"lift",-2,2.3,dx=-6,pitch=-3,neck=-4,shut=true,jaw=2,tail=-7},
    {"bank",-2,3,dx=-5,pitch=-2,neck=-4,shut=true,tail=-10},
    {"high",-1,4,dx=-2,neck=-2,tail=-4},{"push",0,5},
  }},
  {"defeat",6,{
    {"push",-1,1,dx=-3,pitch=-3,neck=-4,jaw=2},
    {"bank",-3,2,pitch=-2,tail=6},{"glide",-2,3,pitch=1,tail=4},
    {"fold",0,4,pitch=4,tail=-2},{"lift",3,5,pitch=7,tail=-7},
    {"bank",6,6,pitch=10,tail=-16},{"high",10,7,pitch=12,tail=-24},
  }},
  -- Open beak and raise crest 0–29. Pull in the wings 30–41.
  -- Talons strike 42–53, then a braking stroke clears the lane 54–71.
  {"dive",6,{
    {"glide",0,0,pitch=2,crest=2},{"bank",-1,1,neck=-1,crest=4,jaw=2},
    {"high",-2,2,neck=-2,crest=6,jaw=4,pitch=-2},
    {"high",-3,3,neck=-2,crest=7,jaw=4,pitch=-2},
    {"push",-2,4,crest=6,jaw=3,pitch=1},
    {"glide",0,5,pitch=5,tail=-9,reach=4},
    {"level",1,6,pitch=6,tail=-16,reach=9},
    {"bank",1,7,pitch=3,tail=-20,reach=16},
    {"high",1,8,pitch=1,tail=-17,reach=17},
    {"push",0,9,reach=10,tail=-7},{"level",-1,10,reach=4},{"low",-2,11},
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local name,hold,keys=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first,elapsed=frame+1,0
    for i,k in ipairs(keys) do
      local face=name=="turn" and i>3 and -dir or dir
      if name=="defeat" then k.shut=true end
      if name=="pursuit" then k.pitch,k.neck,k.tail=2,2,-5 end
      frame=frame+1
      draw(s:cel("bird",frame),face,k)
      local ticks=name=="patrol" and i>8 and 8 or hold
      s:duration(frame,round((elapsed+ticks)*1000/60)-round(elapsed*1000/60))
      elapsed=elapsed+ticks
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s

-- Dustveil / N06. Side view, copper spurs on saffron legs. Floor anchor (54,82).
local palette=require("palette")
for _,swatch in ipairs({
  {"night","#22203c"},{"blue","#293566"},{"sea","#16607a"},{"jade","#02999a"},
  {"pool","#44d4ba"},{"foam","#aeffe0"},{"plum","#823246"},{"rust","#c04b32"},
  {"fire","#f34528"},{"fruit","#ff8429"},{"amber","#ffc027"},{"sun","#ffeb8a"},
  {"milk","#fff9d8"},{"sand","#f9d99a"},{"clay","#d79169"},{"dusk","#945669"}
}) do palette[#palette+1]=swatch end
local s=px.sprite{w=108,h=96,palette=palette}
local function round(x) return math.floor(x+.5) end
local function draw(c,face,k)
  local dx,dy=k.x or 0,k.y or 0
  local span=k.span or 1
  local function X(x) return 54+face*round((x-54)*span) end
  local ox,oy=0,0
  local function points(...)
    local a,b={...},{}
    for i=1,#a,2 do b[#b+1]={X(a[i]+ox),round(a[i+1]+oy)} end
    return b
  end
  local function p(col,...) c:poly(points(...),col) end
  local function l(col,...) c:path(points(...),col) end
  local function e(col,x,y,w,h) c:ellipse(X(x+ox),round(y+oy),round(w*span),h,col,true) end
  local function leg(near,t)
    local x,y,u,v=t[1],t[2],t[3],t[4]
    local a,b=(near and 51 or 58)+dx,49+dy
    local mid,hi=near and "amber" or "fruit",near and "sun" or "amber"
    local function bone(ax,ay,bx,by)
      for i=-2,2 do
        local h=math.abs(ax-bx)>math.abs(ay-by)
        local m,n=h and 0 or i,h and i or 0
        l((i==2 or i==-2) and "plum" or i==1 and "rust" or i==0 and mid or hi,ax+m,ay+n,bx+m,by+n)
      end
    end
    bone(a,b,u,v)
    bone(u,v,x,y)
    e("plum",u,v,3,3) e(mid,u,v-1,2,2) l(hi,u-2,v-1,u,v-2)
    l("rust",u,v+1,u+2,v)
    ox,oy=x,y
    p("plum",-5,2,-1,-2,2,-2,5,0,9,1,10,3,-5,3)
    p(mid,-4,2,-1,-1,2,-1,8,2,4,2,0,1)
    l("outline",3,2,5,3,7,3)
    l(hi,-1,0,2,0,4,1)
    p("rust",1,-1,6,-3,9,-7,9,-4,7,-1,4,1)
    l("fruit",2,-1,6,-3,9,-7)
    l("sun",3,-1,6,-3,7,-4)
    ox,oy=0,0
  end
  leg(false,k.far or {60,77,54,63})
  if not k.kick then leg(true,k.near or {42,77,40,63}) end
  ox,oy=dx,dy
  -- Paired rudders with a staggered gold band.
  local t=k.tail or 0
  for i=0,1 do
    local x,y=12-i*5,42-i*10+t
    p("night",45,39,x+9,y-2,x,y,x+7,y+5,41,49)
    p("sea",41,40,x+10,y-2,x+1,y,x+12,y+3)
    p("jade",39,40,x+10,y-2,x+1,y,x+15,y+1)
    l("pool",x+3,y,x+10,y-2,x+16,y-1+t*-.15)
    p("amber",x+8,y-1,x+12,y-1,x+15,y+4,x+12,y+4)
    l("sun",x+9,y-1,x+12,y-1)
  end
  local hx,hy=71+(k.head or 0),24+(k.nod or 0)
  p("dusk",29,42,46,34,57,35,hx-6,hy-2,hx+4,hy+5,70,43,65,52,58,56,47,56,38,51)
  p("sand",32,41,54,36,hx-5,hy-4,hx+6,hy+3,69,44,64,51,55,54,42,51)
  p("milk",44,42,58,33,hx-6,hy-1,hx+2,hy+2,66,42,58,51,51,52)
  p("clay",58,53,66,48,68,44,66,45,70,38,70,44,65,51)
  p("night",60,34,hx-6,hy-4,hx+4,hy+3,69,36,65,43,65,38,60,41)
  p("jade",63,33,hx-4,hy,hx+2,hy+4,67,37,67,34,64,37)
  -- Flight feathers fan out from the shoulder.
  local fan=k.fan or 0
  for i=0,3 do
    local x,y=22+i*4,50+i*2-fan*(1-i*.15)
    p("night",52,34+i*2,x+5,y-6,x-2,y,x+11,y,53,49)
    p("sea",52,35+i*2,x+6,y-5,x,y,x+13,y-2,50,45)
    l("jade",x,y,x+9,y-4,48,39+i)
    l("pool",x+4,y-2,x+9,y-4)
    l("sand",x+7,y-3,x+9,y-1)
  end
  p("night",31,41,41,35,51,32,58,33,62,38,61,44,56,49,46,51,38,50)
  p("sea",31,41,43,34,54,33,59,35,60,41,55,46,47,48,42,47)
  p("jade",32,41,43,34,53,33,58,35,54,39,47,42,41,41)
  p("pool",35,39,44,34,53,33,49,36,43,36)
  l("foam",41,36,45,34,48,34)
  for i=0,2 do
    local x,y=38+i*5,44-i
    p("blue",x,y,x+6,y-5,x+4,y,x+2,y+2)
    l("pool",x,y,x+4,y-3)
  end
  e("night",55,39,4,4) e("amber",55,38,3,3) e("fire",56,38,2,2)
  l("sun",53,37,55,36)
  -- Three wind-swept crest plumes tense forward before the flick.
  ox,oy=dx+hx,dy+hy
  local flare=k.crest or 0
  for i=0,2 do
    local x,y=-24+4*i+flare,-6-i*5+(k.wind or 0)
    p("plum",0,-3,-9,-1,x+4,y+4,x,y,x+10-.48*flare,y+1,2,-9)
    p("fire",1,-7,-8,-3,x+5,y+3,x,y,x+9-.48*flare,y+1)
    l("fruit",x,y,x+8-.48*flare,y+1,0,-8)
    l("amber",x,y,x+4-.24*flare,y+1)
  end
  p("night",-12,0,-7,-7,1,-9,7,-7,10,-3,9,3,4,8,-4,9,-10,5,-7,4)
  p("sea",-12,0,-6,-6,1,-8,6,-6,9,-3,0,-4,-7,0)
  p("jade",-11,-1,-6,-6,0,-8,3,-7,-4,-4)
  l("pool",-7,-5,-2,-8,1,-8)
  p("sand",-11,2,-4,1,1,3,8,1,6,6,1,8,-8,6,-5,5)
  p("milk",-11,2,-4,1,1,3,6,2,2,5,-5,5)
  p("rust",7,-2,12,-2,17,1,13,4,8,4,6,2)
  p("amber",7,-2,12,-2,17,1,9,1)
  l("sun",8,-2,11,-2,13,-1)
  l("outline",8,2,14,2,17,1)
  l("plum",10,0,11,0)
  if k.shut then
    l("milk",-1,0,2,-1,5,0)
  else
    e("fruit",3,-1,3,3) e("amber",3,-1,2,2) e("outline",4,-1,1,2)
    l("milk",2,-2,3,-2)
  end
  p("fire",-6,-6,2,-5,7,-3,3,-3,-2,-4)
  l("sun",-5,-6,0,-5,3,-4)
  if k.kick then
    ox,oy=0,0
    leg(true,k.near)
  end
  c:outline("outline")
end
-- Leg keys are the foot and hock. Alternate support by half a stride.
local function stride(run)
  local feet=run and {
    {65,77,52,62},{57,77,45,65},{49,77,38,61},{34,71,34,56},
    {30,64,39,54},{42,59,46,54},{59,62,54,55},{70,70,56,59}
  } or {
    {60,77,51,63},{56,77,48,64},{52,77,45,63},{48,77,42,63},
    {44,77,40,63},{43,72,41,60},{52,67,46,57},{61,71,52,59}
  }
  local keys={}
  for i=1,8 do
    local j=(i-1)%4+1
    keys[i]={
      near=feet[i],far=feet[(i+3)%8+1],
      y=(run and {1,3,0,-3} or {0,1,0,-1})[j],
      tail=({2,0,-2,-1})[j]-(run and 3 or 0),
      fan=(run and {9,6,3,7} or {1,0,-1,0})[j],
      head=({0,2,2,0})[j]+(run and 7 or 0),
      nod=({0,-1,0,1})[j]+(run and 9 or 0),
      wind=({1,-1,0,2})[j]+(run and 5 or 0)
    }
  end
  return keys
end
local clips={
  {"idle",150,{
    {},{nod=-1,tail=1},{y=-1,head=1,tail=2,wind=1},{y=-1,head=2,tail=2,wind=2},
    {head=2,wind=1,tail=1},{head=1,nod=1,shut=true},{y=1,nod=1,tail=-2,wind=-1},{tail=-1}
  }},
  {"patrol",100,stride(false)},
  {"turn",100,{
    {},{span=.84,head=-6,y=2,tail=-4,near={48,73,43,59}},
    {span=.57,head=-10,y=3,tail=-6,fan=6,near={52,77,45,64}},
    {span=.57,head=-6,y=2,tail=-3,fan=8,near={48,77,45,64}},
    {span=.84,head=1,y=-1,tail=4,far={59,72,52,59}},{}
  }},
  {"pursuit",50,stride(true)},
  {"hurt",50,{
    {x=-2,y=2,head=-3,shut=true},{x=-4,head=-5,nod=-2,shut=true,tail=8,fan=10,crest=6},
    {x=-3,y=-1,head=-5,shut=true,tail=9,fan=10,crest=8},
    {x=-1,y=1,head=-2,tail=4,fan=5,crest=4},{}
  }},
  -- Collapse onto breast, neck and crest settle last. No host lift.
  {"defeat",100,{
    {x=-3,head=-4,tail=8,fan=6},{x=-2,y=4,head=-3,nod=2,fan=12},
    {y=9,nod=8,tail=-9,fan=15,near={43,77,36,68}},
    {y=17,nod=15,head=5,tail=-15,fan=8,near={51,77,35,73},far={68,77,49,74}},
    {y=24,nod=23,head=10,tail=-17,fan=2,near={53,77,34,77},far={69,77,48,77}},
    {y=21,nod=20,head=9,tail=-4,fan=4,near={53,77,34,77},far={69,77,48,77}},
    {y=24,nod=23,head=11,tail=2,wind=6,near={53,77,34,77},far={69,77,48,77}},
    {y=24,nod=23,head=11,tail=2,wind=6,near={53,77,34,77},far={69,77,48,77}}
  }},
  -- Spur Flick. Curl the leg up to the breast, then snap out on 700 ms.
  {"attack",100,{
    {x=1,y=2,head=-2,tail=-2,crest=4},
    {x=2,y=3,head=-3,tail=-5,crest=10,near={48,70,41,60}},
    {x=3,y=2,head=-4,tail=-7,crest=17,near={57,63,46,57}},
    {x=3,head=-5,fan=3,tail=-8,crest=23,near={64,53,51,54}},
    {x=3,head=-5,fan=5,tail=-8,crest=26,near={65,51,52,54}},
    {x=2,y=2,head=-7,fan=9,tail=-5,crest=26,near={67,55,53,55}},
    {x=2,y=1,head=-9,fan=16,tail=1,crest=24,near={78,60,62,54}},
    {x=3,y=-2,head=-9,fan=23,tail=9,crest=18,near={92,46,74,51}},
    {x=3,y=-1,head=-7,fan=18,tail=12,crest=9,near={87,49,71,53}},
    {x=2,y=2,head=1,nod=4,fan=8,tail=6,crest=2,near={71,62,55,59}},
    {x=1,y=3,head=3,nod=4,tail=-2,near={49,73,42,62}},{}
  }}
}
local frame=0
for _,clip in ipairs(clips) do
  local name,ms,keys=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first=frame+1
    for i,k in ipairs(keys) do
      frame=frame+1
      k.kick=name=="attack" and i>=3 and i<=10
      if name=="defeat" then k.shut=true end
      draw(s:cel("bird",frame),name=="turn" and i>3 and -dir or dir,k)
      s:duration(frame,ms)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s

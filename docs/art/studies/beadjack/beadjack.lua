-- Beadjack, N09. Side-on study of a brass weevil that sips rising mana.
-- 100 x 86, ground (50,70). Persimmon enamel, straw bamboo, violet glass.
local palette=require("palette")
for _,sw in ipairs({
  {"ink","#26223d"},{"steel","#42516a"},{"tin","#869aa7"},
  {"rust","#72323a"},{"copper","#b46326"},{"honey","#f6a335"},
  {"lemon","#ffdb76"},{"milk","#fff9d8"},
  {"lac","#97263a"},{"red","#e64526"},{"peel","#ff8530"},
  {"pool","#351464"},{"plum","#5e219e"},{"wave","#903eeb"},
  {"foam","#e39cff"},{"glass","#637ece"},{"ice","#9cdbef"},
  {"mint","#54efde"},{"reed","#a59638"}
}) do palette[#palette+1]=sw end
local s=px.sprite{w=100,h=86,palette=palette}
local function round(x) return math.floor(x+.5) end
local function draw(c,face,k)
  local dx,dy=k.dx or 0,k.dy or 0
  local turn=k.turn or 0
  local wave=k.wave or 0
  local ox,oy=0,0
  local function points(...)
    local a,t={...},{}
    for i=1,#a,2 do t[#t+1]={ox+a[i],oy+a[i+1]} end
    return t
  end
  local function p(col,...) c:poly(points(...),col) end
  local function l(col,...) c:path(points(...),col) end
  local function e(col,x,y,w,h) c:ellipse(ox+x,oy+y,w,h or w,col,true) end
  local function pin(x,y,r,far)
    e("outline",x,y,r)
    e(far and "steel" or "copper",x,y,r-1)
    e(far and "tin" or "lemon",x-1,y-1,r-2)
    if r>3 then e("rust",x,y,1) end
  end
  local function leg(side,far)
    local x,y=48+dx+side*(far and 8 or 12),51+dy
    local u,v=48+side*(far and 11 or 24),66
    -- Alternate diagonal pairs. Each planted foot travels 4 px back per pose.
    local step,lift=0,0
    if k.step then
      local phase=(k.step+(((side==1)~=far) and 0 or 4))%8+1
      step=({8,4,0,-4,-8,-6,0,6})[phase]
      lift=({0,0,0,0,0,4,7,5})[phase]
      if k.run then lift=lift*1.4 end
    end
    local spread=k.spread or 0
    u,v=u+step+side*(spread-turn),v-round(lift)
    local a=x+side*((far and 10 or 14)+spread-turn)+round(step*.55)
    local b=y-3-round(lift*.7)
    local light=far and "tin" or "lemon"
    local mid=far and "steel" or "honey"
    p("outline",x,y-3,a,b-3,a+3*side,b,u+side*2,v,u-2*side,v,a-3*side,b+4,x,y+4)
    p(mid,a-side*2,b,a+side*2,b,u+side,v,u-side,v)
    l(light,a-1,b,u-1,v-1)
    p(far and "steel" or "lac",x,y-2,a,b-2,a,b+2,x,y+3)
    p(far and "tin" or "red",x,y-2,a,b-2,a,b,x,y+1)
    l(far and "steel" or "peel",x,y-2,a,b-2)
    pin(a,b,4,far)
    p("outline",u-3,v-4,u+2,v-4,u+5,v+2,u-3,v+2)
    p(far and "steel" or "red",u-2,v-3,u+1,v-3,u+3,v+1,u-2,v+1)
    l(light,u-2,v-2,u+1,v-2)
    if not far then
      l("peel",u-2,v,u-2,v+1,u+1,v+1)
      pin(x,y,5,false)
    end
  end
  leg(-1,true)
  leg(1,true)
  -- Blown glass. Horizontal sections taper towards a swept-back neck.
  ox,oy=40+dx+turn,39+dy
  local fill=k.fill or 0
  for y=-21,13 do
    local r=round(15*math.sqrt(math.max(0,1-(y/15)^2)))
    local a,b=-r,r
    if y < -4 then a=-14+round((-4-y)^2/75) end
    if y < -6 then b=14+round((y+6)*1.3) end
    for x=a,b do
      local surface=-4-fill+round(1.7*math.sin(x*.25+wave))
      local col=x+y*.45<-3 and "ice" or "glass"
      if y>=surface then
        col=x+y<1 and "plum" or "pool"
        if y==surface then col="foam" elseif y<surface+3 then col="wave" end
        if x>=b-2 and y>1 then col="wave" end
      end
      if x==a or x==b then col="ink"
      elseif x==a+1 then col="ice" elseif x==b-1 then col="glass" end
      c:px(ox+x,oy+y,col)
    end
  end
  p("milk",-10,-14,-8,-16,-10,-6,-12,-4,-12,-8)
  l("milk",-12,-1,-12,1)
  l("milk",-8,-12,-8,-10)
  l("ice",1,-14,6,-10)
  l("ice",7,-8,8,-7)
  l("ice",11,1,10,5,8,7)
  local by=3-round(2*math.cos(wave))-round(fill*.65)
  local bx=-5+round(math.sin(wave))
  e("wave",bx,by,2)
  e("foam",bx-1,by-1,1)
  e("foam",3,by+1,1)
  if fill>4 then
    e("wave",-3,-6,2)
    e("milk",-4,-7,1)
    l("foam",1,-4,2,-6)
  end
  -- Slanted pressure stopper.
  p("outline",-15,-23,-5,-27,-1,-19,-12,-15)
  p("copper",-14,-23,-6,-26,-2,-20,-12,-16)
  p("red",-13,-23,-6,-25,-5,-23,-12,-20)
  l("lemon",-13,-23,-7,-25)
  l("ink",-12,-19,-4,-22)
  l("honey",-12,-18,-4,-21)
  l("milk",-11,-18,-8,-19)
  -- Riveted cradle and counterweight.
  ox,oy=48+dx,50+dy
  p("outline",-24,-9,-18,-5,-8,-3,6,-5,18,-8,17,3,9,8,-11,8,-22,2)
  p("rust",-23,-7,-16,-3,-5,-2,14,-5,10,5,-12,6,-21,1)
  l("lemon",-23,-8,-17,-4,-7,-2,9,-4)
  p("red",-12,-1,7,-2,9,3,-7,4)
  l("peel",-9,-1,6,-2)
  pin(0,1,3)
  -- Hinged bamboo pipette. The outer sleeve follows the suction stroke.
  ox,oy=63+dx-2*turn+(k.neck or 0),40+dy+(k.nod or 0)
  local tx,ty=k.tip or 23,k.dip or 14
  local a,b=round(tx*.66),round(ty*.42)+1
  p("outline",4,0,a+2,b-3,tx+2,ty-1,tx-2,ty+1,a-2,b+3,4,6)
  p("reed",5,0,a,b-2,tx+1,ty-1,tx-1,ty+1,a,b+2,5,5)
  l("lemon",6,1,a,b-1,tx,ty-1)
  l("honey",a,b,tx,ty)
  if k.fire then
    l("foam",7,4,tx,ty)
    l("milk",7,3,tx,ty-1)
  end
  pin(a,b,3)
  e("outline",tx,ty,3)
  e("honey",tx,ty,2)
  e(k.fire and "foam" or "pool",tx+1,ty+(ty>6 and 1 or 0),1)
  if k.bead then
    e("pool",tx+2,ty+k.bead,2)
    e("foam",tx+1,ty+k.bead-1,1)
  end
  -- Persimmon hood and the inquisitive single glass eye.
  e("outline",-2,0,12,11)
  e("lac",-2,-1,11,9)
  e("red",-3,-3,10,7)
  p("peel",-12,-6,-7,-10,0,-10,4,-8,-5,-6,-12,-2)
  l("lemon",-10,-7,-7,-9,-3,-9)
  e("outline",1,2,9,8)
  e("copper",1,2,8,7)
  e("lemon",0,1,7,6)
  e("ink",1,2,7,6)
  if k.shut then
    l(k.off and "steel" or "mint",-3,2,0,3,5,2)
  else
    local gaze=k.look or 0
    local ex=3-round(turn*.5)
    e("rune_d",ex-1,3,5,4)
    e("mint",ex,2,4,4)
    e("ink",ex+1,2+gaze,2,3)
    e("milk",ex-1,gaze,1)
    l("rune_l",ex-3,3,ex-2,4)
    if k.aim then
      p("ink",-4,-2,7,-2,7,1,4,1)
      l("lemon",-3,-3,6,0)
    end
  end
  l("milk",-5,0,-3,-3,-1,-4)
  pin(-10,1,3)
  if turn>=5 then
    e("outline",3,9,4)
    e("honey",3,9,3)
    e("pool",3,9,2)
  end
  ox,oy=0,0
  leg(-1,false)
  leg(1,false)
  c:outline("outline")
  if face<0 then
    c:map(function(x,y) return c:get(99-x,y) or false end)
  end
end
-- The legs fold under a full flask on defeat. The floor stays fixed.
-- Bead Jet releases at 700 ms from (93,45) right or (6,45) left.
-- The host owns the single travelling bead.
local function stride(run)
  local keys={}
  for i=1,8 do
    local phase=(i-1)%4+1
    keys[i]={step=i-1,run=run,dy=(run and {2,1,-2,-1} or {1,0,-1,0})[phase],
      neck=run and 3 or 0,nod=({0,1,0,-1})[phase],tip=run and 25 or 23,
      dip=(run and {9,11,10,8} or {13,15,16,14})[phase],aim=run}
  end
  return keys
end
local clips={
  {"idle",150,{
    {},{dy=1,dip=16,look=1},{dy=2,dip=18,look=1,bead=6},
    {dy=1,dip=17,look=1,bead=5},{dip=13,bead=3},
    {dy=-2,tip=19,dip=10,shut=true,fill=2},
    {dy=-1,dip=11,fill=1},{dip=13},
  }},
  {"patrol",100,stride(false)},
  {"turn",100,{
    {},{turn=2,dy=2,tip=15,dip=12},{turn=6,dy=-1,tip=6,dip=8},
    {turn=6,dy=-2,tip=6,dip=9},{turn=2,dy=1,tip=15,dip=13},{},
  }},
  {"pursuit",50,stride(true)},
  {"hurt",50,{
    {dx=-3,dy=1,tip=16,dip=8,shut=true},
    {dx=-6,dy=-3,tip=16,dip=1,shut=true,fill=2},
    {dx=-5,dy=-2,dip=4,shut=true},{dx=-2,dy=2,dip=10},{},
  }},
  {"defeat",100,{
    {dx=-3,dy=-2,dip=6},{dx=-4,dy=-3,dip=3},
    {dx=-3,dy=2,dip=10},{dy=8,spread=3,dip=16},
    {dy=10,spread=6,dip=15},{dy=8,spread=5,dip=12},
    {dy=10,spread=6,dip=15,off=true,wave=0},
    {dy=10,spread=6,dip=15,off=true,wave=0},
  }},
  {"attack",100,{
    {dy=1,dip=12,aim=true},
    {dx=-1,dy=2,tip=18,dip=9,fill=2,aim=true},
    {dx=-2,dy=3,tip=16,dip=6,fill=5,aim=true},
    {dx=-3,dy=4,tip=14,dip=4,fill=8,aim=true},
    {dx=-4,dy=5,tip=12,dip=4,fill=11,aim=true},
    {dx=-5,dy=5,tip=12,dip=4,fill=13,aim=true,fire=true},
    {dx=-4,dy=3,tip=14,dip=4,fill=14,aim=true,fire=true},
    {dy=1,tip=30,dip=4,fill=-3,aim=true,fire=true},
    {dx=-4,dy=-2,tip=28,dip=1,shut=true,fill=-4},
    {dx=-3,dy=-1,tip=24,dip=6,fill=-3},
    {dx=-1,dy=2,tip=22,dip=12,fill=-2},{dip=15},
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local name,ms,keys=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first=frame+1
    for i,k in ipairs(keys) do
      k.wave=k.wave or (i-1)*math.pi/4
      if name=="defeat" then k.shut=true end
      frame=frame+1
      draw(s:cel("body",frame),name=="turn" and i>3 and -dir or dir,k)
      s:duration(frame,ms)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s

-- Buoybell, N15 ferry marker. Ground at (54,82). The host supplies travel
-- and the expanding pressure front on the eighth sounding pose.
local palette=require("palette")
for _,sw in ipairs({
  {"wine","#72263c"},{"rust","#b22e31"},{"scarlet","#ec4633"},{"coral","#ff8351"},
  {"pearl","#fffae2"},{"ivory","#ffe3ae"},{"glaze","#c49875"},{"cove","#594052"},
  {"verdigris","#14546a"},{"tide","#1a9391"},{"foam","#6fece2"},
  {"umber","#6d3226"},{"bronze","#b05d29"},{"honey","#f39d37"},{"gold","#ffda62"},
  {"plum","#39175e"},{"berry","#63279b"},{"lilac","#b069ed"},{"spark","#edcfff"},
}) do palette[#palette+1]=sw end
local s=px.sprite{w=108,h=92,palette=palette}
local round=function(n) return math.floor(.5+n) end

-- Diagonal pairs alternate. A planted pad recedes four pixels per pose.
local stride={8,4,0,-4,-8,-6,0,6}
local rise={0,0,0,0,0,4,6,3}
local function draw(c,face,k)
  local base=58+k.y
  local x=k.x or 0
  local h=base-(k.open or 0)
  local function line(a,b,d,e,col) c:line(54+face*a,b,54+face*d,e,col) end
  local function bar(a,d,y,col) line(a,y,d,y,col) end
  local function oval(a,b,r,t,col) c:ellipse(54+face*a,b,r,t,col,true) end
  local function disc(a,b,r,col) oval(a,b,r,r,col) end
  local function bolt(a,b)
    disc(a,b,2,"umber")
    disc(a,b-1,1,"honey")
    bar(a-1,a,b-1,"ivory")
  end
  local function shaft(a,b,d,e,far)
    for i=-3,3 do
      line(a+i,b,d+i,e,math.abs(i)==3 and "outline" or far and "pants"
        or i==-1 and "iron_l" or i<=0 and "iron" or "iron_d")
    end
  end
  local function leg(side,far)
    local step=far and 14 or 26
    local foot=side*(step+(k.spread or 0))
    local y=79
    local dx,lift=0,0
    if k.phase then
      local j=(k.phase-1+((side==1)~=far and 0 or 4))%8+1
      dx,lift=stride[j],rise[j]
      if k.run then lift=round(lift*1.5) end
    elseif k.pivot and ((side==1)~=far) then
      lift=k.pivot
    end
    foot=foot+dx
    y=y-lift
    local knee=x+side*(step+2+(k.spread or 0))+round(dx*.55)
    local joint=math.min(base+5-round(lift*.7),y-5)
    for offset=-2,2 do
      local col=math.abs(offset)==2 and "outline" or far and "pants_d" or offset<0 and "iron_l" or "iron_d"
      line(x+side*11,base-4+offset,knee,joint+offset,col)
    end
    shaft(knee,joint,foot,y-3,far)
    disc(knee,joint,5,"outline")
    disc(knee,joint,4,far and "wine" or "rust")
    if not far then
      oval(knee-1,joint-1,3,3,"scarlet")
      bar(knee-3,knee-1,joint-3,"coral")
      bolt(knee,joint)
    end
    oval(foot,y-2,5,3,"outline")
    oval(foot,y-3,4,2,far and "umber" or "bronze")
    bar(foot-3,foot+1,y-4,far and "bronze" or "gold")
    bar(foot-5,foot+5,y-1,"iron_d")
    bar(foot-5,foot+5,y,"pants_d")
    bar(foot-4,foot-1,y-2,far and "iron_d" or "iron")
  end
  leg(-1,true)
  leg(1,true)
  leg(-1,false)
  leg(1,false)

  -- The bell's lower lip stays on its chassis when the cap is hoisted.
  oval(x,base,19,4,"outline")
  oval(x,base,17,3,"bronze")
  for i=-14,14,4 do line(x+i,base,x+i,base+2,"umber") end
  for y=h-5,base-2 do
    bar(x-18,x+18,y,"outline")
    bar(x-16,x+16,y,"plum")
    bar(x-13,x+8,y,"berry")
    bar(x-12,x-10,y,"lilac")
    bar(x+10,x+12,y,"lilac")
  end
  if h<base-4 then
    -- A sloping meniscus and air bubbles under the raised collar.
    for j=-14,14 do
      local y=h-2+round(math.sin((j+base)*.45))
      line(x+j,h-3,x+j,y,"coat_d")
      bar(x+j,x+j,y,"lilac")
    end
    bar(x-12,x-10,h-2,"spark")
    bar(x+1,x+2,h,"spark")
    bar(x+3,x+3,h+1,"spark")
  end
  for _,i in ipairs({-16,-5,7,16}) do
    line(x+i,h-5,x+i,base-2,"bronze")
    line(x+i-1,h-5,x+i-1,base-2,"gold")
  end
  local function lip(y,r)
    bar(x-r+1,x+r-1,y-2,"umber")
    bar(x-r,x+r,y-1,"honey")
    bar(x-r,x+r,y,"bronze")
    bar(x-r+1,x+r-1,y+1,"umber")
    bar(x-r+3,x+4,y-1,"gold")
    bar(x-r+6,x-math.min(7,r-2),y-1,"pearl")
    if r>14 then bar(x+11,x+13,y,"honey") end
  end
  lip(base-1,23)

  -- Ball-ended clapper on a telescoping rod.
  local rod=h-39-(k.hoist or 0)
  shaft(x,h-25,x,rod,false)
  disc(x,rod,6,"outline")
  disc(x,rod,5,"bronze")
  disc(x-1,rod-1,4,"honey")
  disc(x-2,rod-2,3,"gold")
  bar(x-3,x-1,rod-3,"pearl")
  bar(x-4,x-3,rod-2,"pearl")
  bar(x+2,x+3,rod+2,"honey")
  lip(h-32,7)
  -- A vitreous enamel shell. Shade each profile with its own brass edging.
  local width={7,10,12,13,14,15,16,16,17,17,18,18,18,18,18,18,18,18,18,18,18,18,18,19,19,20,20,21,22}
  for i,r in ipairs(width) do
    local y=h-32+i
    local stripe=i>=10 and i<=17
    local a,b,d,e="wine","rust","scarlet","coral"
    if stripe then a,b,d,e="cove","glaze","ivory","pearl" end
    bar(x-r,x+r,y,a)
    bar(x-r+1,x+r-4,y,b)
    bar(x-r+2,x+round(r*.38)-math.max(0,i-18),y,d)
    if i<9 then bar(x-r+2,x+6-i,y,e)
    else bar(x-r+4,x-r+7,y,e) end
    if i==3 or i==4 then bar(x-r+3,x-r+8,y,"pearl") end
    if i>17 and i<26 then bar(x+r-2,x+r-1,y,"rust") end
  end
  -- Gilt scrolling on the cheek.
  line(x-11,h-9,x-6,h-11,"honey")
  line(x-6,h-11,x-5,h-13,"gold")
  bar(x-7,x-6,h-13,"ivory")
  bar(x-3,x-1,h-10,"gold")
  lip(h-5,22)
  for _,i in ipairs({-17,-8,3,14}) do bolt(x+i,h-6) end

  -- A sleeved side float feeds the glass band through a copper elbow.
  local float=x-(k.flank or 18)
  local cy=h-16+(k.sway or 0)
  for i=-2,2 do
    local col=i==-1 and "gold" or i<1 and "bronze" or "umber"
    line(float-6+i,cy,float-6+i,h-9,col)
    line(float-6+i,h-9,float-3+i,h-6,col)
  end
  oval(float,cy,6,10,"outline")
  oval(float,cy,5,9,"wine")
  oval(float-1,cy-1,4,8,"scarlet")
  oval(float-2,cy-4,2,4,"coral")
  for i=-2,2 do
    bar(float-5,float+5,cy+i,"glaze")
    bar(float-5,float+2,cy+i,"ivory")
    bar(float-4,float-2,cy+i,"pearl")
  end
  bar(float-2,float+2,cy-9,"gold")
  bar(float-4,float-3,cy-6,"ivory")
  bar(float-2,float+2,cy+9,"honey")

  -- A single deep-water lens swivels across the shell to sight a new lane.
  local a=x+(k.eye or 12)
  local b=h-17+(k.look or 0)
  disc(a,b,11,"wine")
  disc(a,b-1,10,"bronze")
  disc(a-1,b-2,9,"honey")
  disc(a-2,b-2,8,"gold")
  disc(a+1,b,8,"outline")
  disc(a+1,b,7,"verdigris")
  disc(a,b-1,6,"pants_d")
  if not k.shut then
    disc(a+3,b,4,"tide")
    disc(a+3,b-1,3,"foam")
    oval(a+4,b-1,1,2,"pearl")
    bar(a-3,a-1,b-4,"rune_l")
    bar(a-4,a-3,b-3,"foam")
  else
    bar(a-3,a+5,b,"iron")
  end
  bar(a-5,a-2,b-9,"pearl")
  bar(a+2,a+5,b+8,"honey")
  c:outline("outline")
end

local clips={
  {"idle",150,{
    {y=0,open=2},{y=-1,open=2,sway=1},{y=-2,open=2,look=-1},
    {y=-2,open=2,sway=-1,look=-1,hoist=1},{y=-1,open=2,sway=-1,hoist=1},
    {y=0,open=2,look=1},{y=1,open=2,shut=true},{y=1,open=2,sway=1},
  }},
  {"patrol",100,{
    {y=1,open=2,sway=-1},{y=2,open=1},{y=-1,open=2,sway=2},{y=-2,open=2,sway=1,hoist=1},
    {y=1,open=2,sway=-1,look=1},{y=2,open=1,look=1},{y=-1,open=2,sway=2},{y=-2,open=2,sway=1},
  }},
  {"turn",100,{
    {y=1,open=1,eye=12},{y=3,eye=7,pivot=3,flank=20},
    {y=0,open=1,eye=1,pivot=5,flank=21,shut=true},
    {y=-1,open=2,eye=1,pivot=5,flank=21,shut=true},
    {y=2,open=1,eye=9,pivot=2,flank=20},{y=0,open=2},
  }},
  {"pursuit",50,{
    {x=3,y=2,open=2},{x=4,y=4,sway=-2},{x=4,y=0,sway=1},{x=3,y=-3,open=1,sway=2},
    {x=3,y=2,open=2},{x=4,y=4,sway=-2},{x=4,y=0,sway=1},{x=3,y=-3,open=1,sway=2},
  }},
  {"hurt",50,{
    {x=-4,y=2,shut=true},{x=-8,y=-3,shut=true,sway=3,hoist=3},
    {x=-6,y=-2,shut=true,sway=1,hoist=4},{x=-3,y=3,sway=-2,open=1},{y=1,open=2},
  }},
  {"defeat",100,{
    {x=-4,y=0,open=2},{x=-5,y=-4,open=2,hoist=2,sway=3},
    {x=-3,y=1,open=3,hoist=3,shut=true},{y=8,open=2,spread=3,shut=true,sway=-3},
    {y=17,spread=7,shut=true,look=3},{y=14,spread=8,shut=true,look=3,sway=2,hoist=3},
    {y=17,spread=9,shut=true,look=4,sway=2},{y=18,spread=9,shut=true,look=4,sway=3},
  }},
  -- Brace, expose the tank, hoist the clapper. The feet stay planted
  -- through the stroke and release their grip during refill.
  {"attack",100,{
    {y=2,open=1},{y=5,spread=2,sway=-2},{y=6,spread=4,open=4,hoist=2},
    {y=6,spread=4,open=8,hoist=4,sway=2},{y=6,spread=4,open=10,hoist=6,sway=1,look=-1},
    {y=7,spread=4,open=11,hoist=6,look=-2},{y=7,spread=4,open=10,hoist=3,look=2},
    {y=12,spread=4,shut=true,sway=-3},{y=6,spread=4,open=4,sway=3,hoist=2},
    {y=4,spread=3,open=3,sway=2},{y=1,spread=1,open=2,sway=1},{y=0,open=2},
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local name,ms,poses=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first=frame+1
    for i,k in ipairs(poses) do
      local face=name=="turn" and i>3 and -dir or dir
      if name=="pursuit" or name=="patrol" then
        k.phase=i
        k.run=name=="pursuit"
        if k.run then k.eye=14 end
      end
      frame=frame+1
      draw(s:cel("bell",frame),face,k)
      s:duration(frame,ms)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s

-- Root Sluicebell. Blue channel markings over teal enamel and cast brass.
-- 104 x 86, ground (52,74). Host supplies travel and both Flush Gate streams.
local palette=require("palette")
for _,swatch in ipairs({
  {"navy","#113039"},{"blue","#135156"},{"lake","#127e7a"},{"sky","#28ba9f"},
  {"stripe","#1844b5"},{"stripe_l","#287dff"},{"stripe_d","#172960"},
  {"ice","#76dceb"},{"pearl","#fffbe1"},{"bronze","#683338"},{"rust","#ad5430"},
  {"gold","#e59232"},{"lemon","#ffda68"},{"fire","#ff681b"},
  {"wine","#33155d"},{"grape","#692caa"},{"lilac","#bf78f7"},
}) do palette[#palette+1]=swatch end
local s=px.sprite{w=104,h=86,palette=palette}
local round=function(x) return math.floor(x+.5) end
local function draw(c,face,k)
  local function line(t,x,y,u,v) c:line(52+face*x,y,52+face*u,v,t) end
  local function bar(t,x,y,u,v)
    for j=y,v do line(t,x,j,u,j) end
  end
  local function oval(t,x,y,w,h) c:ellipse(52+face*x,y,w,h,t,true) end
  local function ring(x,y,w,h)
    oval("outline",x,y,w,h)
    oval("bronze",x,y,w-1,h-1)
    oval("gold",x,y-1,w-1,h-2)
    oval("lemon",x-1,y-2,w-2,h-3)
    oval("rust",x,y+1,w-2,h-3)
    oval("outline",x,y,w-3,h-3)
    line("pearl",x-2,y-h+1,x,y-h+1)
  end
  local function rim(x,y,w)
    bar("outline",x-w,y,x+w,y+4)
    bar("rust",x-w+1,y+1,x+w-1,y+3)
    bar("gold",x-w+1,y+1,x+round(w*.3),y+2)
    line("lemon",x-w+1,y+1,x+w-2,y+1)
    bar("pearl",x-round(w*.6),y+1,x-round(w*.4),y+2)
    line("gold",x+w-2,y+2,x+w-2,y+3)
  end
  local x,y=k.x or -3,41+(k.dy or 0)
  local turn=k.turn or 1
  -- Paired piston feet. The far pair follows the opposite diagonal.
  local function leg(side,far)
    local step=k.a
    if side*(far and -1 or 1)~=1 then step=k.b end
    local h=x+side*14+(far and 6 or -3)
    local u=-3+side*(17+(k.spread or 0))+(far and 6 or -3)+(step and step[1] or 0)
    local v=73-(step and step[2] or 0)
    for i=-3,3 do
      line(math.abs(i)==3 and "outline" or i==-1 and "iron_l" or "iron_d",h+i,y+14,u+i,v-4)
    end
    oval("outline",u,v-4,5,4)
    oval(far and "bronze" or "rust",u,v-4,4,3)
    oval(far and "rust" or "gold",u-1,v-5,3,2)
    bar("outline",u-6,v-3,u+7,v)
    bar(far and "iron_d" or "blue",u-5,v-3,u+6,v-1)
    line(far and "iron" or "ice",u-4,v-3,u+4,v-3)
    line("outline",u+2,v-2,u+2,v)
    if not far then line("lemon",u-2,v-6,u,v-6) end
  end
  for _,far in ipairs({true,false}) do leg(-1,far) leg(1,far) end

  -- Pressure whistle and its fluted neck.
  local a=x-round(10*turn)
  local b=y-31-(k.rise or 0)-(k.vent or 0)
  bar("outline",a-6,b+1,a+6,y-15)
  bar("bronze",a-5,b+2,a+5,y-16)
  for i=-4,4,3 do
    bar("gold",a+i,b+3,a+i+1,y-19)
    line(i<0 and "lemon" or "rust",a+i,b+4,a+i,y-19)
  end
  rim(a,b,8)
  rim(a,y-24,8)
  -- Curved enamel plates. The lower skirt flares over a ribbed bellows.
  local z=y-(k.rise or 0)
  local base=y+14
  bar("outline",x-23,z+6,x+23,base+2)
  for j=z+7,base,3 do
    line("iron",x-22,j,x+22,j)
    line("iron_d",x-22,j+1,x+22,j+1)
    line("iron_l",x-15,j,x-9,j)
  end
  line("outline",x-7,z-22,x+7,z-22)
  for j=-21,10 do
    local w=round(24*math.sqrt(1-(math.min(0,j)/22)^2))+math.max(0,round(j*.24))
    line("outline",x-w,z+j,x+w,z+j)
    if j< -13 then
      local prev=round(24*math.sqrt(1-((j-1)/22)^2))
      line("outline",x-w,z+j-1,x-prev,z+j-1)
      line("outline",x+prev,z+j-1,x+w,z+j-1)
    end
    local function fill(t,left,right)
      left,right=math.max(left,-w+1),math.min(right,w-1)
      if left<=right then line(t,x+left,z+j,x+right,z+j) end
    end
    fill("navy",-w,w)
    fill("blue",-w+1,19-round(j*.33))
    fill("lake",-w+1,10-round(j*.65))
    fill("sky",-w+1,-4-round(j*.98))
    -- Twin blue enamel bands curve over the pressure dome.
    for _,band in ipairs({-4,5}) do
      local p=band-round(j*.34)+round(j*j*.013)
      fill("stripe_d",p-1,p+5)
      fill("stripe",p,p+4)
      if j< -2 then fill("stripe_l",p,p+3) end
      if j< -12 then fill("ice",p,p+1) end
    end
    if j< -8 then fill("ice",-w+2,-w+4) end
    if j> -6 then fill("sky",-w+2,-w+2) end
  end
  line("pearl",x-15,z-15,x-12,z-17)
  line("pearl",x-11,z-17,x-8,z-17)
  line("ice",x-19,z-11,x-17,z-13)
  rim(x,z+7,27)
  rim(x,base,30)
  for i=-25,25,10 do
    line("bronze",x+i,base+2,x+i+1,base+2)
    line("lemon",x+i,base+1,x+i,base+1)
  end

  -- Twin side valves close in succession, trailing the whistle.
  for i=0,1 do
    local vx=x-round(19*turn)-4+i*8
    local vy=z-9-i*3
    local lid=math.max(0,math.min(6,(k.shut or 0)-i*5))
    bar("outline",vx-3,vy-4,vx+3,vy+4)
    bar("rust",vx-2,vy-3,vx+2,vy+3)
    bar("navy",vx-1,vy-2,vx+1,vy+3)
    for j=0,5,2 do line("iron_l",vx-1,vy-2+j,vx+1,vy-2+j) end
    bar("gold",vx-2,vy-3,vx+2,vy-3+lid)
    line("lemon",vx-2,vy-3+lid,vx+2,vy-3+lid)
  end
  -- Exposed feed pipe, sight glass and sloshing meniscus.
  local gx=x-24+round(14*turn)
  local gy=z+1
  bar("outline",gx-3,gy+4,gx+3,base+1)
  bar("rust",gx-2,gy+4,gx+2,base)
  line("lemon",gx-1,gy+4,gx-1,base)
  ring(gx,gy,10,10)
  oval("blue",gx,gy,6,6)
  oval("ice",gx,gy,5,5)
  for i=-6,6 do
    local h=round(math.sqrt(36-i*i))
    local top=math.max(-h,math.min(h,-1-round(i*i/16)+round((k.wave or 0)*i/6)))
    line("wine",gx+i,gy+top,gx+i,gy+h)
    if h>2 then line("grape",gx+i,gy+top,gx+i,gy+h-2) end
    line("lilac",gx+i,gy+top,gx+i,gy+top)
  end
  line("pearl",gx-4,gy-1,gx-3,gy-4)
  line("pearl",gx-2,gy-4,gx-1,gy-4)
  oval("lilac",gx+2,gy+2,1,1)

  -- Single amber lamp. The visor drops when pressure is lost.
  local ex=x+round(13*turn)
  local ey=z-10+(k.look or 0)
  ring(ex,ey,10,9)
  oval("bronze",ex,ey,6,5)
  local open=k.open or 4
  if open>0 then
    oval("fire",ex+1,ey,5,open)
    oval("lemon",ex+2,ey,4,open-1)
    line("pearl",ex,ey-1,ex+3,ey-1)
  end
  if open<3 then line("gold",ex-5,ey-2,ex+5,ey-2) end

  -- Both barrels telescope from the same elbow. A waist of blue enamel
  -- sets the collar apart from the amber eye above it.
  local mx=x+round(33*turn)+(k.reach or 0)
  local my=math.min(57,y+10+(k.dip or 0))
  local root=x+round(13*turn)
  local w=round(8-3*turn)
  for _,side in ipairs({1,-1}) do
    local v=my+8*side
    local tip=mx-(side==1 and 2 or 0)
    local seat=math.min(root,tip-5)
    oval("outline",seat,v,6,7)
    oval("rust",seat,v,5,6)
    bar("outline",seat,v-6,tip,v+6)
    bar("bronze",seat,v-5,tip,v+5)
    bar("gold",seat,v-5,tip,v+2)
    bar("rust",seat,v+2,tip,v+4)
    line("lemon",seat,v-4,tip,v-4)
    line("pearl",seat+1,v-3,tip-1,v-3)
    if tip-seat>10 then
      local cuff=seat+3
      bar("stripe_d",cuff,v-5,cuff+6,v+5)
      bar("stripe",cuff+1,v-5,cuff+5,v+2)
      bar("stripe_l",cuff+1,v-4,cuff+5,v-1)
      line("ice",cuff+1,v-3,cuff+5,v-3)
    end
    ring(tip,v,w,8)
    oval(k.jet and "sky" or "navy",tip,v,w-3,5)
    oval(k.jet and "ice" or "outline",tip+1,v,w-4,4)
    line(k.jet and "pearl" or "lake",tip-1,v+2,tip+1,v+2)
  end

end

-- While planted, every foot cancels the 4 px/pose advance by the host.
local function walk(run)
  local feet={{8,0},{4,0},{0,0},{-4,0},{-8,0},{-6,3},{0,5},{6,3}}
  local keys={}
  for n=1,8 do
    local beat=(n-1)%4+1
    keys[n]={
      a=feet[n],b=feet[(n+3)%8+1],
      x=run and 0 or -3,dy=({1,2,0,-1})[beat],
      reach=run and 3 or 0,look=run and 2 or 0,
      vent=({1,0,0,1})[beat],dip=({0,1,1,0})[beat],
      wave=({-2,-1,1,2})[beat],rise=run and 1 or 0,
    }
  end
  return keys
end
local off={dy=9,spread=9,open=0,shut=11,reach=-6,dip=-2,vent=-4}
local clips={
  {"idle",150,{
    {},{wave=-1,vent=1},{rise=1,vent=1,dip=-1},{rise=2,wave=1,dip=-1},
    {rise=2,wave=1,vent=-1},{rise=1,open=1},{wave=-1,dip=1,open=3},{dip=1},
  }},
  {"patrol",100,walk(false)},
  {"turn",100,{
    {},{turn=.65,x=-2,dy=-1,a={-3,3},wave=-2},{turn=.18,x=0,dy=2,shut=2,open=3},
    {turn=.18,x=0,dy=1,shut=2,open=3},{turn=.65,x=-2,dy=-1,b={-3,3},wave=2},{},
  }},
  {"pursuit",50,walk(true)},
  {"hurt",50,{
    {x=-6,dy=2,open=1,shut=3},{x=-10,dy=-3,open=0,shut=7,vent=2,wave=3,a={-3,3}},
    {x=-9,dy=-2,open=0,shut=6,dip=-2,wave=2},{x=-5,dy=3,open=2,shut=3,wave=-3},{},
  }},
  {"defeat",100,{
    {x=-6,dy=-2,open=1,wave=3,shut=2},{x=-7,dy=-3,open=0,vent=3,wave=3,dip=-3,shut=4},
    {x=-5,dy=2,open=2,spread=3,vent=2,wave=-3,shut=6},
    {dy=9,spread=9,open=0,shut=9,reach=-3,dip=-2,vent=-2,wave=-2},
    {dy=6,spread=9,open=1,shut=10,reach=-4,vent=1,wave=2},
    {dy=8,spread=9,open=0,shut=11,reach=-5,dip=-1,vent=-2,wave=1},off,off,
  }},
  -- Flush Gate. Lock both side valves, lower the tubes and plant.
  -- Hold the outlets steady through the two streams at 700–1000 ms.
  {"attack",100,{
    {dy=1,shut=3,look=1},{dy=2,shut=6,reach=-2,spread=2,open=2,dip=1},
    {dy=3,rise=3,shut=8,reach=-3,spread=4,vent=1,wave=2,dip=2},
    {x=-5,dy=3,rise=6,shut=11,reach=-4,spread=4,vent=2,wave=2,dip=3},
    {x=-6,dy=3,rise=8,shut=11,reach=-5,spread=4,vent=2,open=5,dip=3},
    {x=-6,dy=4,rise=9,shut=11,reach=-5,spread=4,vent=2,open=5,dip=2,wave=-1},
    {x=-5,dy=4,rise=10,shut=11,reach=-1,spread=4,vent=1,open=5,dip=2,wave=-2},
    {x=1,dy=4,rise=2,reach=7,spread=4,vent=3,open=5,dip=1,wave=-3,jet=true,shut=11},
    {x=-3,dy=3,rise=1,reach=11,spread=4,vent=1,open=5,dip=2,wave=-2,jet=true,shut=11},
    {x=-2,dy=2,rise=1,reach=10,spread=3,vent=-2,dip=3,wave=3,jet=true,shut=6},
    {x=-3,dy=-1,reach=2,spread=1,dip=2,wave=2,open=2},{},
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local name,ms,poses=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first=frame+1
    for n,key in ipairs(poses) do
      frame=frame+1
      draw(s:cel("bell",frame),name=="turn" and n>3 and -dir or dir,key)
      s:duration(frame,ms)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s

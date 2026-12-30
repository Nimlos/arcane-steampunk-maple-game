-- Sluicebell. Reed delta intake sieve, blue fired enamel over cast brass.
-- 104 x 86, ground (52,74). Host supplies travel and the Undertow current.
local palette=require("palette")
for _,swatch in ipairs({
  {"navy","#162141"},{"blue","#183f72"},{"lake","#176bad"},{"sky","#299fd7"},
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

  -- Reed sprig picked out in gold above the glass.
  if turn>.6 then
    line("rust",x-10,z-7,x-2,z-15)
    line("lemon",x-10,z-8,x-2,z-16)
    for i=0,3,3 do
      line("gold",x-8+i,z-10-i,x-9+i,z-13-i)
      line("lemon",x-7+i,z-10-i,x-4+i,z-11-i)
    end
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

  -- Telescoping throat and diamond mesh with opposed sliding shutters.
  local mx=x+round(27*turn)+(k.reach or 0)
  local my=y+10+(k.dip or 0)
  local w=14-round(4*turn)
  for i=x+round(15*turn),mx-2,3 do
    oval("outline",i,my,w-2,12)
    oval("iron_d",i,my,w-3,10)
    oval("navy",i+1,my+2,w-4,9)
  end
  ring(mx,my,w,14)
  local r=w-4
  for j=-10,10 do
    local half=round(r*math.sqrt(1-j*j/105))
    for i=-half,half do
      local t="outline"
      if (i+j)%5==0 or (i-j)%5==0 then t=k.suck and "blue" or "iron" end
      if math.abs(j)>=11-(k.shut or 0) then
        t=(j%4==0 and "navy" or j%4==1 and "sky" or "blue")
        if math.abs(j)==11-k.shut then t="lemon" end
      end
      c:px(52+face*(mx+i),my+j,t)
    end
  end
  for _,i in ipairs({-1,1}) do
    oval("bronze",mx+i*(w-1),my,1,2)
    line("lemon",mx+i*(w-1),my-1,mx+i*(w-1),my)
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
  -- Undertow. Seal, lift the shell, compress over the braced feet, then
  -- shoot out the sieve on frame 8 (700 ms). The current ends off sprite.
  {"attack",100,{
    {dy=1,shut=3,look=1},{dy=2,shut=7,reach=-2,spread=2,open=2},
    {dy=3,rise=3,shut=11,reach=-4,spread=4,vent=1,wave=2},
    {x=-5,dy=3,rise=6,shut=11,reach=-4,spread=4,vent=2,wave=2},
    {x=-6,dy=3,rise=8,shut=11,reach=-4,spread=4,vent=2,open=5},
    {x=-6,dy=4,rise=9,shut=11,reach=-3,spread=4,vent=2,open=5,dip=2,wave=-1},
    {x=-5,dy=4,rise=10,shut=11,reach=1,spread=4,vent=1,open=5,dip=3,wave=-2},
    {x=1,dy=4,rise=2,reach=10,spread=4,vent=3,open=5,dip=3,wave=-3,suck=true},
    {x=0,dy=3,rise=1,reach=9,spread=4,vent=1,open=5,dip=4,wave=-2,suck=true},
    {x=-1,dy=2,rise=1,reach=6,spread=3,vent=-2,dip=3,wave=3},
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

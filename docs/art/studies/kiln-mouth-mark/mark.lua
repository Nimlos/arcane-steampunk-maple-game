-- Kiln Mouth, Iron seam. Origin at screen (105,1).
local palette={table.unpack((require("palette")))}
local function ramp(name,colours)
  local r={}
  for hex in colours:gmatch("%x+") do
    local k=name..(#r+1)
    palette[#palette+1]={k,"#"..hex}
    r[#r+1]=k
  end
  return r
end
local clay=ramp("kiln","241929 322236 423041 563941 724748 925649 af6b55 cd885e eaaa77 ffd299")
local iron=ramp("scale","1e1727 292437 353047 40405a 52526b 6c6779 8f8591 b7a4a2")
local heat=ramp("heat","482136 6c2b2d a33423 d64a1a ff6e1d ff9d24 ffcd45 fff591 fffff0")
local brass=ramp("brz","2c1822 5d3030 965034 c07a45 e9a354 ffdc96 fff4cc")
local jade=ramp("jade","143144 165467 1c8190 38a8ac 75d3c8 baecd8 f7ffe5")
local blue=ramp("cobalt","211f42 203762 2a5185 336fb2 6fb7d2 b1e3e3 fffff1")
local mana=ramp("ink","211334 37184f 5a2073 8b3998 b171d9 e3c9f8 fffae9")
local s=px.sprite{w=430,h=255,palette=palette}
local c=s:layer("kiln")
local abs,sqrt,sin,cos,floor,min,max=math.abs,math.sqrt,math.sin,math.cos,math.floor,math.min,math.max
local function round(x) return floor(x+.5) end
local function shade(r,t) return r[max(1,min(#r,round(t)))] end
local function spot(x,y,r,col) c:circle(x,y,r,col,true) end
local function stud(x,y,r)
  spot(x,y+1,r+1,"outline")
  spot(x,y,r,brass[2])
  spot(x,y-1,r-1,brass[4])
  c:px(x-1,y-1,brass[6])
end
-- Rows wrap round the dome and tighten at the edges. Vary the firing
-- colour per brick, with short, broken glints along the upper arris.
local function brick(x,y,u,v,w,h,l)
  local i,j=floor(u/w),floor(v/h)
  local a,b=u%w,v%h
  local chip=sin(x*.29+y*.27)+.6*sin(floor(x/3)*3.2+floor(y/2)*.94)
  local t=l+sin(i*41+j*33.7)*.9+chip*.35
  if b<1.2 or a<1.2 or a+b<3 then return clay[1] end
  if b<2.2 then t=t+1.6+chip*.6
  elseif b>h-2 or a>w-2 then t=t-1.6
  elseif a<2.3 then t=t+.9 end
  return shade(clay,t)
end
for y=0,254 do
  local h=max(0,201-y)
  local width=204*sqrt(max(0,1-(h/181)^2))
  for x=-205,205 do
    local a=abs(x)
    local col
    if a<=53 and y<44 then
      col=brick(x,y,x+floor(y/10)*14,y+3,28,10,5.7-x*.04)
      if a>=52 or y==5 or y==10 then col="outline"
      elseif y>=6 and y<=9 then col=shade(iron,4-x*.036+(y==6 and 2 or 0)) end
    end
    if a<=width then
      local v=y-19+5*(1-x*x/41616)
      local u=math.asin(x/max(1,width))*width+15*floor(v/12)
      local l=4.2-x*.008+h*.009-1.2*(a/max(width,1))^4
      col=brick(x,y,u,v,29,12,l)
      if width-a<1.6 or y==20 then col="outline" end
    end
    -- Radial arch stones, followed by the recessed opening.
    local dy=max(0,166-y)
    local d=sqrt(x*x+dy*dy)
    if d<131 then
      local u=math.atan(x,dy)*119
      if dy==0 then u=(x<0 and -1 or 1)*(119*math.pi/2+y-166) end
      col=brick(x,y,u+8,130-d,16,19,6.6-x*.01+dy*.004)
      if d>129 or d<113 then col="outline"
      elseif d<115 then col=clay[3] end
    end
    if d<103 and a>6 then
      -- Vertical iron sheets, broad raised binding, radiant inner bevel.
      local edge=min(103-d,a-6,255-y)
      local flake=sin(floor((x+y*.22)/3)*4+floor(y/4)*1.3)
      local t=4.1-x*.005+sin(x*.62)*.42+sin(y*.08+x*.23)*.3+flake*.28
      if a%17==0 then t=t-.9 end
      if edge<1.1 then t=1
      elseif edge<2.1 then t=6.4
      elseif edge<11 then t=t+.6
      elseif edge<13 then t=1.5
      elseif edge<15 then t=2.7 end
      col=shade(iron,t)
      if flake>.87 and sin(x*.58+y*.12)>.6 then col=shade(clay,t+.5) end
      if a<24 and d<102 then
        local k=sin(y*.05)+.6*flake
        if a<10 then col=shade(heat,8.7-(a-7)*2+k)
        elseif a<16+k then col=shade(clay,6-(a-10)*.46+k) end
      end
      if y==244 and a<92 then col=shade(brass,5-a*.022) end
    elseif d<103 then
      -- Four ware shelves glimpsed inside the firing chamber.
      local v=(y-77)%36
      local fire=3+sin(y*.15)+y*.009
      if v>11 and v<31 and (a<4 or v>16 and v<27) then fire=fire+1.6 end
      if v==12 or v==30 then fire=7 end
      if v>=31 then fire=2 end
      if y<77 then fire=1 end
      if x>=4 then fire=10-(6-x)*1.6 end
      if x>=-5 and x<=3 and v>=12 and v<=29 and y>80 then
        local z=abs(x+1)
        if v<16 and z<4 then fire=v==12 and 7 or 4
        elseif v>=16 and z<5 and (v<27 or z<4) then fire=6.9-z*.65+sin(v*.74)*.4
        else fire=2 end
      end
      if y>248 then fire=fire+3 end
      col=shade(heat,fire)
    end
    if col then c:px(215+x,y,col) end
  end
end
for _,side in ipairs({-1,1}) do
  for i=1,10 do
    local a=i*.143
    stud(215+side*round(97*sin(a)),166-round(97*cos(a)),1)
  end
  for y=76,248,19 do stud(215+side*13,y,1) end
  for y=165,249,21 do stud(215+side*97,y,1) end
  for _,y in ipairs({147,229}) do
    for i=48,113 do
      local x=215+i*side
      local r=min(6,i-47)
      c:fill(x,y-r,1,2*r+4,"outline")
      for j=1-r,r-1 do
        local t=4-j*.26+sin(i*.67)*.56
        if i>=100 then t=4+2.4*sin((i-101)*.64) end
        c:px(x,y+j,shade(iron,t))
      end
      if i>=100 then
        c:px(x,y-6,brass[5])
        c:px(x,y+6,brass[3])
      end
    end
    for i=55,94,18 do stud(215+i*side,y,2) end
  end
  local cx=215+side*29
  for y=-14,17 do
    for x=-14,14 do
      local d=sqrt(x*x+y*y)
      if abs(sqrt(x*x+(y-3)^2)-11)<2.6 then c:px(cx+x,193+y,iron[1]) end
      if abs(d-11)<2.6 then
        local t=3.8-(x+y)*.1+sin((d-11)*2)*1.6
        if abs(d-11)>1.65 then t=1 end
        c:px(cx+x,193+y,shade(brass,t))
      end
    end
  end
  stud(cx,181,4)
  c:fill(cx-2,180,5,7,brass[2])
  c:line(cx-1,180,cx-1,185,brass[5])
end
-- Feed line and glass cup. The bright reflection sits above the purple fill.
local bends={{46,95},{64,95},{73,86},{96,86},{114,68},{135,62},{144,54},{144,40}}
for j=6,-5,-1 do
  for i=2,#bends do
    local p,q=bends[i-1],bends[i]
    local n=max(abs(p[1]-q[1]),abs(p[2]-q[2]))
    for k=0,n do
      local x=round(p[1]+(q[1]-p[1])*k/n)
      local y=round(p[2]+(q[2]-p[2])*k/n)
      if j==6 then spot(x,y+1,7,"outline")
      else
        local r=(j>0 and mana or iron)
        local col=shade(r,4.7-abs(j+2)*.49+sin(x*.18)*.5)
        if j==-3 then col=iron[8] elseif j==-5 then col=iron[3] end
        if j>=0 then spot(x,y,j,col)
        else c:px(x+(p[1]==q[1] and j or 0),y+(p[1]==q[1] and 0 or j),col) end
      end
    end
  end
end
local function band(x,y,w,h,r)
  c:fill(x-w-1,y-1,w*2+3,h+2,"outline")
  for i=-w,w do
    local a=i/w
    local t=4-1.6*a*a+sin(a*8)*.6
    if abs(a+.46)<.12 then t=6.7 end
    c:fill(x+i,y,1,h,shade(r,t))
    c:px(x+i,y,shade(r,t+1.6))
    c:px(x+i,y+h-1,shade(r,t-1.6))
  end
end
band(144,36,13,6,brass)
for _,x in ipairs({61,81}) do
  local y=x==61 and 95 or 86
  band(x,y-6,2,13,brass)
end
band(42,59,9,13,brass)
band(42,73,15,46,iron)
band(42,91,15,28,mana)
c:fill(33,74,2,35,iron[8])
c:fill(33,75,1,18,brass[7])
c:fill(53,78,1,23,mana[6])
band(42,69,18,6,brass)
band(42,116,18,7,brass)
for x=29,55,13 do stud(x,119,1) end
-- Dipped pots. Glaze stops in long runs on the biscuit foot.
local function pot(cx,y,w,h,r)
  for j=0,h-1 do
    local v=j/h
    local radius=round(w*(v<.19 and .53 or sqrt(max(.25,1-((v-.52)/.61)^2))))
    if v>=.19 and v<.4 then radius=min(radius,round(w*(.55+2.25*(v-.19)))) end
    for i=-radius,radius do
      local a=i/radius
      local u=sin(i*1.25)+.6*sin(i*.66)
      local t=4.8-a*1.5-a*a*1.6+sin(v*9)*.35-v*.7
      if abs(a+.47)<.16 and v>.3 and v<.47 then t=7 end
      if abs(a-.72)<.08 and v<.63 then t=t+1.6 end
      local drip=.67+.09*u
      local col=shade(r,t)
      if v>drip then col=shade(clay,t+3)
      elseif v>drip-.05 or v>=.19 and v<.25 then col=shade(r,t+1.4) end
      if abs(i)==radius or j==h-1 then col="outline" end
      c:px(cx+i,y-h+j,col)
    end
  end
  band(cx,y-h,round(w*.66),3,brass)
end
for _,side in ipairs({-1,1}) do
  local left=side==-1 and 2 or 336
  for y=207,254 do
    for x=left,left+91 do
      local t=3.4+sin(x*.19)+sin(x*.5+y*.124)*.4
      if y<216 then t=5+sin(x*.31) end
      if y==207 then t=7.5 end
      if y==216 or y==217 or (x-left)%23<1 or x==left+91 then t=1 end
      local col=shade(iron,t)
      if y==207 or y==208 and x%11<5 then col=shade(brass,t-1.7) end
      c:px(x,y,col)
    end
  end
  local outer=side==-1 and 20 or 409
  pot(outer,207,18,47,side==-1 and blue or jade)
  pot(outer-side*31,207,14,32,side==-1 and jade or blue)
  pot(outer-side*58,207,13,37,jade)
  pot(outer-side*43,207,9,19,blue)
end
return s

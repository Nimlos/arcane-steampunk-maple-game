-- Supper Bend, 312 × 258. A side-on willow cutaway in rain and lamplight.
local palette={table.unpack((require("palette")))}
local function ramp(prefix,colours)
  local names={}
  for hex in colours:gmatch("%x+") do
    local name=prefix..(#names+1)
    names[#names+1]=name
    palette[#palette+1]={name,"#"..hex}
  end
  return names
end
local bark=ramp("wet","181929 222132 302c37 423740 53454a 685655 79695c 929080 b8ccc1")
local warm=ramp("hearth","281923 392026 4a2925 603222 753a20 88441f a45522 c26923 dc802a f29d36 ffbe53 ffdf81 fff7c2")
local copper=ramp("roof","39212a 563039 753c34 96503b b56543 d57d47 ef9e5e ffc886")
local aqua=ramp("rain","1b323b 28494c 366262 548080 79a29a a7caca e1faff")
local green=ramp("leaf","132734 1c3c40 28524b 406e55 65905c 94ae60 c7cf78")
local s=px.sprite{w=312,h=258,palette=palette}
local c=s:layer("Supper Bend")
local sin,abs,sqrt=math.sin,math.abs,math.sqrt
local function round(x) return math.floor(x+.5) end
local function tone(r,t) return r[math.max(1,math.min(#r,round(t)))] end
local function f(x,y,w,h,t) c:fill(x,y,w,h,t) end
local function l(x,y,u,v,t) c:line(x,y,u,v,t) end
local function e(x,y,w,h,t) c:ellipse(x,y,w,h,t,true) end
local function p(t,...) c:path({...},t) end
local ink="outline"
local function edge(nodes,y)
  for i=2,#nodes do
    local a,b=nodes[i-1],nodes[i]
    if y<=b[1] then
      local t=(y-a[1])/(b[1]-a[1])
      local m,n=nodes[math.max(1,i-2)],nodes[math.min(#nodes,i+1)]
      return a[2]+t*(b[2]-a[2]+(1-t)*((a[2]-m[2]-b[2]+a[2])*(1-t)+(b[2]-a[2]-n[2]+b[2])*t)*.5)
    end
  end
  return nodes[#nodes][2]
end
-- Twisting grain follows the left buttress and the two lips of the hollow.
local trunk={{0,143},{16,191},{34,205},{52,181},{78,125},{116,94},{151,71},{189,42},{222,31},{242,16},{255,5}}
local lip={{91,177},{100,163},{129,132},{155,115},{195,98},{217,94},{236,101},{248,111},{255,94}}
local right={{91,177},{102,212},{122,235},{147,248},{173,257},{194,255},{235,237},{248,216},{255,220}}
for y=0,255 do
  local a=round(edge(trunk,y)+1.4*sin(y*.29)+sin(y*.71))
  local b,d=round(edge(lip,math.max(91,y))),round(edge(right,math.max(91,y)))
  for x=a,310 do
    local u=x+.46*sin(.86*y)+.45*sin(.67*x+.2*y)
    local t
    if y>91 and x>=b and x<=d then
      local v=u+8*sin(y*.048+x*.018)+2*sin(y*.127+x*.05)
      local light=math.exp(-((x-169)^2+(y-143)^2)*.00061)
      local fire=math.exp(-((x-223)^2+(y-223)^2)*.001)
      local g=sin(v*.43)+.65*sin(v*.87)+.46*sin(v*1.77)
      local value=3.1+7.8*light+3*fire+.53*g+.7*sin(v*.116)
      if y>=236 then
        local row=(y-236)%7
        value=4.4+6*math.exp(-((x-179)/54)^2)+.55*sin(x*.32+y*6)+.76*sin(y*4+x*.03)
        if row==0 then value=value-3 elseif row==1 then value=value+1.4 end
      end
      t=tone(warm,value)
    else
      local dist=math.abs(x<b and b-x or x-d)
      local split=math.min(1,math.max(0,(x-166)/24))
      local v=u-((.54*a+.46*b)*(1-split)+.72*d*split)+5*sin(y*.079+x*.036)+2*sin(y*.21+x*.07)
      local grain=sin(v*.36)+.74*sin(v*.81)+.44*sin(v*1.57)+.27*sin(v*2.7)
      local value=3.8+grain+sin(v*.17)+1.4*sin(v*.072)-.009*(x-a)
      if x-a<3 then value=value+3 end
      if y>90 and dist<16+grain*3 then
        t=tone(warm,8.7+grain-.34*dist+sin(y*.15))
      else
        t=tone(bark,value)
      end
      if x==a then t=ink end
    end
    c:px(x,y,t)
  end
end
-- Ridges rising out of the roots and crossing the fork.
local curves=require("arcane.curves")
local function ridge(a,b,d,h,w)
  local pts=curves.cubic(a,b,d,h,175)
  for i,pt in ipairs(pts) do
    local r=round(w*sin((i-1)*math.pi/175)^.67)
    e(pt[1],pt[2],r,r,bark[1])
  end
  for i,pt in ipairs(pts) do
    local r=round(w*sin((i-1)*math.pi/175)^.67)
    for k=1-r,r-1 do
      local color=tone(bark,4.2-k*1.6/r+.9*sin(k*1.6+i*.09)+.6*sin(i*.27))
      l(pt[1]+k,pt[2]-1,pt[1]+k,pt[2]+1,color)
    end
  end
end
ridge({14,254},{70,224},{38,198},{102,132},6)
ridge({35,255},{94,221},{48,203},{122,119},7)
ridge({63,255},{85,235},{79,212},{95,186},4)
ridge({231,254},{280,221},{277,175},{247,120},7)
ridge({272,247},{298,133},{234,100},{259,1},10)
ridge({116,108},{165,39},{254,71},{219,0},8)
ridge({159,74},{231,57},{240,33},{231,0},5)
-- Willow whips, lit from the rainy side.
local function whip(x,y,h,drift,light)
  local function at(v) return round(x+drift*v/h+sin(v*.066)*2) end
  for i=0,h-1 do l(at(i),y+i,at(i+1),y+i+1,green[2]) end
  for i=1,h,7 do
    local side=i%2==0 and 1 or -1
    local t=light+sin(i*4+x)
    local height=round(13+3*sin(i+x))
    for j=0,height do
      local u=at(i)+side*round(6*sin(j*1.9/height))
      local width=round(2.4*sin(j*math.pi/height))
      local v=y+i+j
      f(u-width,v,2*width+1,1,green[1])
      if width>0 then f(u-width+1,v,2*width-1,1,tone(green,t-.25)) end
      if width==2 then c:px(u-1,v,tone(green,t+1.6)) end
    end
  end
end
for _,a in ipairs({{31,-8,51,3,3},{47,-15,105,-7,4},{57,-11,80,-3,3},
  {74,-17,63,8,4},{91,-12,32,-4,4},{99,-7,57,-6,5},{122,-6,27,-4,4},
  {152,-8,48,-10,5},{157,-11,35,0,4},{192,-19,42,2,3},
  {214,-15,34,-8,4},{258,-10,53,-9,4},{266,-14,46,-7,5},{277,-10,88,7,5}}) do
  whip(table.unpack(a))
end
for _,patch in ipairs({{65,173,16},{85,150,20},{105,135,12},{263,152,10},{47,233,12},{271,227,16},{251,240,12}}) do
  for i=1,patch[3] do
    local x=patch[1]+round(9*sin(i*7))
    local y=patch[2]+round(9*sin(i*13))
    local h=round(5+3*sin(i))
    local t=4.8+sin(i*3+patch[1])
    e(x,y,4,h,green[1])
    e(x-1,y,3,h-1,tone(green,t-1))
    e(x-2,y-2,2,math.max(1,h-3),tone(green,t))
    l(x-3,y-h+1,x-1,y-h+1,tone(green,t+1))
  end
end

-- Spear leaves at the base, catching stray amber on their edges.
for _,root in ipairs({{31,253},{56,239},{75,252},{259,250},{272,235},{281,253}}) do
  for i=-3,3 do
    local x,y=root[1],root[2]
    local h=round(12-2*abs(i)+sin(i*6.7+x)*4)
    for j=0,45 do
      local u=x+round(j*i*.117)
      local v=y-round(h*sin(j*.046))
      local w=round(3*sin(j*math.pi/45))
      f(u-w,v,2*w+1,1,green[1])
      if w>0 then f(u-w+1,v,2*w-1,1,tone(green,2.7+j*.063+sin(i*3+x))) end
      if w>1 then c:px(u-w+1,v,tone(green,5+j*.042)) end
    end
  end
end

-- Repoussé copper leaf, raised veins running from the spine to the drip edge.
local cap={{52,151},{54,133},{62,121},{84,109},{128,80},{166,70},{202,72},{232,86},{250,95}}
local rim={{52,151},{54,141},{62,128},{84,115},{124,110},{142,111},{166,106},{189,108},{206,105},{229,105},{250,99}}
for x=52,250 do
  local a,b=round(edge(cap,x)),round(edge(rim,x))
  for y=a,b+2 do
    local h=(y-a)/math.max(1,b-a)
    local u=x+sqrt(math.max(0,y-a))*6
    local v=sin(.22*u+.38*sin(.061*u))
    local grain=sin(x*.5+y*.28)+.45*sin(x*1.9+y*1.4)+.55*sin(x*.11+y*.4)
    local t=4.15+.53*grain+1.05*sin(u*.071)+.6*sin(u*.27)+h*.83
    local color=tone(copper,t)
    if sin(u*.12)+grain*.5>.63 then color=tone(aqua,t-1.15) end
    if v<-.96 then color=copper[2] elseif v<-.84 then color=tone(copper,t+1.3) end
    if y==a then color=x<162 and aqua[6] or copper[6]
    elseif y==a+1 then color=aqua[4]
    elseif y==b then color=tone(copper,7+grain)
    elseif y==b+1 then color=copper[3]
    elseif y==b+2 then color=ink end
    c:px(x,y,color)
  end
end
p(aqua[6],{52,150},{52,140},{54,132},{59,124},{65,119},{79,111},{90,106})
for i=0,3 do
  c:path(curves.cubic({70,118+i},{134,97+i},{163,46+i},{250,96+i}),({copper[3],copper[8],copper[5],copper[2]})[i+1])
end
f(240,88,18,16,ink)
f(241,89,16,14,warm[5])
f(241,89,16,1,warm[10])
for _,x in ipairs({243,255}) do
  for _,y in ipairs({92,99}) do
    e(x,y,2,2,ink)
    e(x,y-1,1,1,warm[9])
  end
end
f(246,84,7,24,ink)
f(247,85,5,22,warm[7])
f(248,85,2,21,warm[10])
f(247,86,5,1,warm[12])
f(246,96,7,2,warm[4])
for _,x in ipairs({62,78,94,105,119,124,145,176,207}) do
  local y=round(edge(rim,x))
  p(aqua[6],{x-2,y},{x,y+3},{x+1,y})
  f(x-1,y,1,2,aqua[7])
end

-- Lantern and its crossed wire guard.
l(169,109,169,121,ink)
c:ellipse(169,122,5,5,ink,false)
f(164,126,11,3,ink)
f(161,129,17,3,ink)
f(159,132,21,3,ink)
f(160,133,19,1,warm[9])
f(160,135,19,19,warm[3])
f(162,135,15,18,warm[10])
e(169,145,6,8,warm[11])
e(169,146,4,6,warm[13])
l(161,135,177,153,warm[6])
l(177,135,161,153,warm[6])
f(161,136,1,15,warm[12])
f(161,154,17,2,ink)
f(163,156,13,2,warm[3])
f(162,154,11,1,warm[10])
f(164,130,6,1,warm[8])

-- Low oak bench, cleanly framed against the wall.
e(155,242,53,2,warm[2])
for _,x in ipairs({112,196}) do
  local direction=x==112 and -1 or 1
  for i=0,19 do
    local u=x+direction*round(i/6)
    f(u-4,222+i,9,1,ink)
    f(u-3,222+i,6,1,warm[4])
    f(u-2,222+i,3,1,tone(warm,7+sin(i*.33)))
    f(u-3,222+i,1,1,warm[9])
  end
end
f(102,215,105,9,ink)
for x=103,205 do
  local t=6+3*math.exp(-((x-169)/34)^2)
  for y=216,222 do
    c:px(x,y,tone(warm,t+.5*sin(x*.37+y)+.6*sin(x*.089+y*3)+(218-y)*.57))
  end
end
f(104,216,101,1,warm[10])
f(149,216,49,1,warm[12])
for _,x in ipairs({167,188}) do
  f(x-6,215,13,1,warm[3])
  f(x-5,214,11,1,warm[7])
  for i,w in ipairs({8,8,7,7,6,5,4,3}) do
    local y=205+i
    f(x-w,y,2*w+1,1,warm[6])
    f(x-w+1,y,2*w-1,1,warm[11])
    f(x-w+2,y,math.max(1,2*w-5),1,warm[13])
  end
  f(x-8,205,17,1,ink)
  f(x-7,206,15,1,warm[13])
  f(x-5,207,11,1,warm[9])
  f(x-3,213,7,1,warm[12])
end

-- Iron stove with five vents.
e(232,242,19,2,warm[2])
for _,x in ipairs({218,246}) do
  local dx=x==218 and -1 or 1
  for i=0,3 do l(x+i,231,x+i+dx*3,241,i==1 and bark[6] or ink) end
end
f(216,207,34,27,ink)
f(218,208,30,24,bark[3])
f(218,208,3,23,bark[5])
for _,y in ipairs({205,231}) do
  f(213,y,40,5,ink)
  f(214,y+1,38,3,bark[4])
  f(215,y+1,25,1,bark[7])
  f(216,y+1,7,1,warm[11])
end
e(233,221,13,10,bark[6])
e(233,222,13,10,bark[2])
f(220,221,27,9,ink)
for x=223,243,5 do
  local y=215+round(abs(233-x)*.31)
  f(x-1,y,3,228-y,copper[5])
  f(x-1,y+2,3,226-y,warm[9])
  f(x,222,1,5,warm[12])
end
-- High bail, curved open spout and domed kettle.
for i=0,2 do
  c:ellipse(233,179+i,14,12,i==1 and warm[10] or ink,false)
end
for i=0,5 do
  c:path(curves.cubic({209,184+i},{216,182+i},{211,196+i},{222,191+i}),({ink,warm[10],warm[12],warm[8],warm[5],ink})[i+1])
end
c:ellipse(249,190,4,5,ink,false)
for y=181,204 do
  local r=round(16*sqrt(1-((y-194)/14)^2))
  for k=-r,r do
    local u=k+sin(y*.43)*.72
    local shine=math.exp(-((u+7)^2+(y-190)^2)*.034)
    local t=7.6-.137*u+3.3*shine+sin(y*.25)+.6*sin(u*.63)+.33*sin(k*2+y*1.3)
    if abs(k)==r or y==204 then t=1 elseif k==1-r then t=11 end
    c:px(233+k,y,tone(warm,t))
  end
end
e(233,182,11,3,ink)
e(233,182,10,2,warm[8])
f(224,182,8,1,warm[12])
f(224,184,19,1,warm[10])
e(233,178,3,3,ink)
e(233,178,2,2,warm[9])
f(232,177,2,1,warm[13])
p(warm[13],{223,192},{225,189},{228,188})
return s

-- Loom Reach, Town 02 shade loom. Healthy delta, 272 x 244, behind the deck.
-- Local silk dyes and sunset reflections are for this scene study.
local palette = {table.unpack((require("palette")))}
for _,dye in ipairs({
  {"wine","#732f49"},{"madder","#ae3c4b"},{"coral","#dc574e"},{"poppy","#f77a59"},
  {"peach","#ffa770"},{"sun","#ffdd84"},{"silk","#fff3c6"},
  {"night","#302451"},{"dusk","#453472"},{"iris","#685197"},{"lilac","#a17aba"},
  {"straw","#df962e"},{"olive","#726728"},{"cane","#ad9f38"},{"spark","#edbfff"}
}) do palette[#palette+1]=dye end
local s=px.sprite{w=272,h=244,palette=palette}
local c=s:cel("frame",1)
local floor,abs,sin,cos,min,max=math.floor,math.abs,math.sin,math.cos,math.min,math.max
local function round(x) return floor(x+.5) end
local function shade(r,t) return r[max(1,min(#r,round(t)))] end
local ink="outline"
local metal={ink,"leather_d","leather","brass_d","brass","straw","brass_l","sun","silk"}
local wood={ink,"hair_d","leather_d","leather","hair_l","leather_l","skin","brass_l"}
local indigo={"pants_d","night","dusk","coat","iris","lilac","skin_l"}
local coral={"hair_d","wine","madder","coral","poppy","peach","sun"}
local thread={"hair","hair_l","skin_d","skin","peach","sun","silk"}
local function stud(x,y)
  c:circle(x,y,2,"leather_d",true)
  c:fill(x-1,y-1,3,3,"brass")
  c:line(x-1,y-1,x,y-1,"silk")
  c:px(x-1,y,"brass_l")
  c:px(x+1,y+1,"leather")
end
local function collar(x,y,w,h)
  for j=0,h-1 do
    local cut=(j==0 or j==h-1) and 1 or 0
    for i=cut,w-1-cut do
      local u=i/w
      local v=(j==0 or j==h-1 or i==0 or i==w-1) and 1
        or j==1 and 8 or j==h-2 and 4 or j==h-3 and 6
        or u<.12 and 6 or u<.26 and 8 or u<.39 and 6
        or u<.62 and 5 or u<.83 and 3 or 5
      c:px(x+i,y+j,metal[v])
    end
  end
end
local function diamond(x,y,rx,ry,r)
  for j=-ry,ry do
    local a=round(rx*(1-abs(j)/ry))
    for i=-a,a do
      local k=round((a-abs(i))*#r/rx)
      c:px(x+i,y+j,shade(metal,r[1+k] or r[#r]))
    end
  end
end

-- Crown of ripe rice. The grains turn with each nodding stem.
local function reed(x,y,f,control,up,span,drop,grain)
  local function at(t)
    return x+f*round(2*t*(1-t)*control+t*t*span), y+round(2*t*(1-t)*up+t*t*drop)
  end
  for i=0,64 do
    local t=i/64
    local a,b=at(t)
    local wide=grain and 1 or round(2.4*sin(t*3.14))
    c:line(a-wide,b,a+wide,b,"leather_d")
    c:px(a,b,grain and "straw" or "olive")
    if wide>0 then c:px(a-1,b,grain and "sun" or "cane") end
  end
  if grain then
    for i=0,7 do
      local a,b=at(.4+i*.084)
      local _,d=at(.46+i*.084)
      local off=i%2==0 and -1 or 2
      b,d=b+off,d+off
      for j=-2,2 do
        c:line(a,b+j,a+f*4,d+j,({"brass_d","sun","straw","brass","leather"})[j+3])
      end
      c:px(a+f,b-1,"silk")
      c:line(a+f*4,d,a+f*6,d+(d>b and 1 or 0),"brass_d")
    end
  end
end
for _,f in ipairs({-1,1}) do
  local x=136+f*79
  reed(x,51,-f,13,-57,35,-40)
  reed(x,51,f,23,-42,31,5)
  reed(x,52,f,2,-61,41,-40,true)
  reed(x,53,f,18,-63,49,-23,true)
  reed(x,54,f,10,-55,43,-17,true)
  reed(x+f*9,108,f,9,-38,30,-21)
  reed(x+f*5,94,f,5,-27,4,-43)
  -- Splayed timbers. Long grain follows the slope, splitting at knots.
  for y=41,240 do
    local t=(y-41)/199
    local mid=x+f*31*t
    local r=8+8*t
    for a=floor(mid-r),round(mid+r) do
      local u=(a-mid)/r
      local knot=math.exp(-((y-102-20*f)/14)^2)
      local grain=u*13+.75*sin(y*.096+u*5)+knot*2*sin(5*u)
      local v=sin(grain*1.35)+.55*cos(grain*3+y*.23)+.4*sin(7*u+y*.19)
      local light=u<-.8 and 7 or u<-.59 and 6 or u<.2 and 4.5 or u<.57 and 3.8 or 2.5
      c:px(a,y,abs(u)>.94 and ink or shade(wood,max(2,light+.88*v-(y<66 and 1 or 0))))
    end
  end
  collar(x-10,46,21,14)
  stud(x,52)
  local mid=136+f*92
  collar(mid-12,128,25,7)
  diamond(mid,131,5,5,{2,8,6,3,7,5})
  -- Knee brace and cast shoes.
  local pivot=136+f*87
  for j=0,48 do
    local a=pivot+round(j*.78)*f
    for i=-5,5 do
      local n=abs(i)==5 and 1 or i==-4 and 8 or i>2 and 3 or 5+.62*sin(j*.4+i*3)
      c:px(a+i,176+j,shade(metal,n))
    end
  end
  collar(pivot-6,174,13,9)
  stud(pivot,178)
  stud(pivot+f*17,198)
  local foot=136+f*122
  collar(foot-8,220,17,18)
  stud(foot,226)
  collar(foot-12,232,25,11)
  collar(136+f*102-9,234,19,9)
end

-- Exposed arcane feed. Brass elbow runs back into the right timber.
local pipe={{220,85},{225,95},{229,147},{230,151},{239,156},{241,161},{241,173}}
for i,col in ipairs({ink,"leather","brass","sun","brass","leather",ink}) do
  local bend={}
  for k,p in ipairs(pipe) do bend[k]={p[1]+i-4,p[2]} end
  c:path(bend,col)
end
collar(212,84,21,10)
collar(230,169,19,9)
for y=98,139 do
  local x=225+round((y-98)*.1)
  for i=-5,5 do
    local a=abs(i)
    c:px(x+i,y,a==5 and ink or i==-4 and "linen_l" or a==3 and "lilac"
      or i==4 and "coat" or y<105-.12*i*i and "iron" or "night")
  end
  if y>=105 then
    local k=x+round(2*sin((y-103)*.22))
    c:px(k+1,y,"lilac")
    c:px(k,y,"spark")
  end
end
collar(218,96,15,7)
collar(222,136,15,8)

-- Both shafts have domed flanges. Reflections curve around the rim.
c=s:cel("rollers",1)
local function barrel(cx,cy,w,r,curve)
  for j=-r,r do
    local v=j/r
    local dx=round(curve*v*v)
    for i=0,w-1 do
      local light=v<-.88 and 7 or v<-.63 and 6 or v<-.39 and 8 or v<-.21 and 6
        or v<.2 and 5 or v<.56 and 3 or v<.78 and 5 or 3
      local n=(abs(j)==r or i==0 or i==w-1) and 1
        or i==1 and light+1 or i==w-2 and light-1 or light
      c:px(cx+i+dx,cy+j,metal[n])
    end
  end
end
barrel(63,50,147,12,0)
barrel(35,222,203,5,0)
for _,f in ipairs({-1,1}) do
  barrel(132+f*65,50,9,18,-2*f)
  barrel(134+f*57,50,5,14,-f)
  local post=136+f*89
  collar(post-4,212,9,31)
  barrel(post-4,222,9,14,-2*f)
  barrel(133+f*79,222,7,13,-f)
end
-- Strands spread toward the comb. Keep open sky between the threads.
c=s:cel("warp",1)
for i=-18,18 do
  local a,b=136+round(i*2.72),136+round(i*3.4)
  c:line(a+1,54,b+1,149,i%2==0 and "skin_d" or "skin")
  c:line(a,54,b,149,i%3==0 and "silk" or "sun")
end
local function silk(r,n,x,y)
  local rib=x+round(.6*sin(y*.08+x*.08))
  local fibre=.52*sin(.85*x+1.12*y)+.87*sin(rib*2.14-y*.07)+.52*sin(y*1.6)+.78*cos(x*1.6)
  return shade(r,n+.48*fibre)
end
local function motif(x,y,w,h,r,n)
  local d=abs(x/w)+abs(y/h)
  if d>1 then return r,n end
  if d>.78 or (d<.60 and d>.31) or d<.12 then return thread,4.7+(n-4)*.7 end
  return indigo,n-.8
end

-- The indigo distributary curls between three woven diamonds.
c=s:cel("weave",1)
for y=145,216 do
  local t=(y-145)/71
  local w=round(61+15*t)
  for i=-w,w do
    local x=i*76/w
    local channel=179-14*(1-2/(1+math.exp((x-3)/8)))+3*sin((x+15)*.055)
    local d=y-channel
    local width=13+14*math.exp(-((x-19)/23)^2)
    local r=d>0 and d<width and indigo or coral
    local n=4.2+.22*sin(x*.32)-.25*x/76
    if r==indigo then
      n=n-.6
      if abs(d-5)<.9 or abs(d-width+2)<.55 then r,n=thread,4.7 end
    end
    if abs(i)>w-2 then r,n=thread,4 end
    r,n=motif(x,y-194,29,18,r,n)
    r,n=motif(x+46,y-170,13,9,r,n)
    r,n=motif(x-55,y-171,10,7,r,n)
    r,n=motif(x+48,y-205,6,5,r,n)
    if y<152 and i%3==0 then r,n=thread,6 end
    if y>204 then n=n-(y-204)*.25 end
    c:px(136+i,y,abs(i)==w and "wine" or silk(r,n,round(x),y))
  end
end
for j=-11,11 do
  for i=-75,75 do
    local ai=abs(i)
    local r=ai>22 and indigo or coral
    local n=j< -9 and 5 or j< -6 and 6 or j< -2 and 4.5 or j<3 and 3.7 or j<8 and 2.5 or 3
    if ai==72 or ai==59 or ai==57 or ai==31 or ai==23 then r=thread end
    r,n=motif(ai-46,j,11,11,r,n)
    r,n=motif(i,j,8,8,r,n)
    c:px(136+i,222+j,(abs(j)==11 or ai==75) and ink or silk(r,n,i,j))
  end
end

-- Keep the completed tapestry stationary. Only the warp pays out.
local liftRows={0,2,1,5,11,17,21,23,24,23,19,12}
local feedSteps={0,1,1,3,7,10,12,13,14,14,15,16}
for frame=2,#liftRows do s:dup_frame(1) end

for frame,lift in ipairs(liftRows) do
  -- One quarter-turn per beat. Four equally spaced rivets on each rim.
  local phase=2*math.pi*feedSteps[frame]/17
  c=s:cel("rollers",frame)
  for _,f in ipairs({-1,1}) do
    for i=-1,0 do
      local angle=phase/4+math.pi*i/2
      local v=sin(angle)
      local y=50+round(16*v)
      local x=136+f*65-round(2*f*v*v)
      if abs(v)<.93 then stud(x,y) else c:line(x-1,y,x+1,y,"leather_d") end
    end
  end
  for j=-13,13 do
    local theta=4*math.asin(j/13)-phase
    local v=j< -10 and 5 or j< -6 and 7 or j< -2 and 6 or j<3 and 4 or j<10 and 3 or 4
    for i=-50,50 do
      local k=i+.45*sin(theta+i*.12)
      local t=1.12*sin(k*2.5)+.66*cos(i*.7+j*.14)
      local seam=cos(theta+i*.022)
      if seam>.96 then t=t-1.6 elseif seam>.79 then t=t+.65 end
      c:px(136+i,50+j,shade(thread,v+t))
    end
  end

  -- Chain links wind in with the full comb. The shaft stays anchored.
  c=s:cel("comb",frame)
  for _,x in ipairs({79,193}) do
    c:fill(x-1,60+lift,2,53-lift,"leather_d")
    for y=109,60+lift,-4 do
      c:line(x-1,y,x-1,y+1,"brass_l")
      c:px(x,y+2,"brass")
    end
    c:circle(x,113,4,"leather_d")
    c:circle(x,113,3,"brass")
    c:line(x-1,110,x+1,110,"sun")
    c:fill(x-1,116,3,7,"leather")
    stud(x,120)
  end
  for i=-20,20 do
    local x=136+round(i*3.1)
    c:fill(x-1,128,2,18,"hair_d")
    c:line(x-1,132,x-1,145,"iron")
    c:line(x-1,140,x-1,145,"iron_l")
  end
  collar(71,121,131,10)
  c:fill(74,123,125,5,"leather")
  for x=76,197,9 do
    c:line(x,125,x+2,124,"brass")
    c:px(x,125,"brass_l")
  end
  barrel(67,127,139,2,0)
  for _,x in ipairs({69,203}) do barrel(x-2,128,5,4,0) end
  diamond(136,125,11,8,{1,5,8,6,3,2,7,8,3,2,6,5})
  c:shift(0,-lift)
end
s:duration(200)
s:tag("Loop",1,#liftRows)
return s

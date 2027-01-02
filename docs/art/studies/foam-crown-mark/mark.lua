-- Foam Crown, 360 x 256. Side view of a midday blowhole at full height.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"basalt","#292638"},{"wet","#3c3a52"},{"slate","#535475"},
  {"facet","#77768e"},{"edge","#aaa4ae"},{"salt","#eed7bb"},
  {"rust","#b97655"},{"tide","#427bbb"},{"surf","#72acde"},
  {"pool","#99cdf0"},{"ice","#bfdefa"},{"haze","#d9eeff"},
  {"mist","#effaff"},{"foam","#fffef8"},
  {"blush","#ffc3cc"},{"coral","#ff8590"},{"apricot","#ffb065"},
  {"ray","#fff182"},{"lime","#b7f695"},{"spring","#74efca"},
  {"sky","#71d8ff"},{"iris","#9ca6ff"},{"violet","#cfacff"},
  {"pearl","#efdbff"},{"pink","#ffe1df"},{"fizz","#ffd593"},
  {"spark","#fff7b5"},{"mint","#ccffe0"},{"veil","#a0f4e3"},
  {"aqua","#a5ebff"},{"petal","#c0caff"},{"dusk","#e2cbff"}
}) do palette[#palette+1]=colour end
local s=px.sprite{w=360,h=256,frames=12,palette=palette}
local round=function(x) return math.floor(x+.5) end
local sin,cos=math.sin,math.cos
local seed=463
local function roll(n)
  seed=(seed*48271)%2147483647
  return seed%n
end
local function rock(c,x,y,w,h)
  local function plane(color,...)
    local pts,args={},{...}
    for i=1,#args,2 do
      pts[#pts+1]={round(x+w*args[i]/20),round(y+h*args[i+1]/20)}
    end
    c:poly(pts,color)
  end
  plane("basalt",0,20,2,7,5,2,14,0,18,3,20,13,20,20)
  plane("wet",0,20,2,7,5,2,14,0,18,3,16,6,14,15,12,16,11,20)
  plane("slate",0,20,2,7,5,2,14,0,17,3,12,5,10,12,7,13,5,20)
  plane("facet",2,13,2,7,5,2,14,0,16,3,9,4,6,8,5,7)
  plane("edge",3,6,5,2,14,0,11,2,7,3)
  plane("salt",4,4,5,2,10,1,7,3)
  plane("wet",4,19,7,10,10,7,8,12,7,12)
  plane("basalt",11,12,12,6,15,5,13,7)
  plane("outline",15,19,16,11,18,7,18,15)
  plane("facet",17,6,17,3,18,4,19,10)
  plane("rust",3,12,4,9,6,7,5,11)
  for i=1,7 do
    local u,v=x+roll(w//2)+w//5,y+roll(h//2)+h//4
    c:line(u,v,u+1,v-1,i%3==0 and "facet" or "wet")
  end
end
local rim=s:layer("Basalt throat")
rim:poly({{88,255},{111,216},{134,209},{175,220},{202,218},{241,204},{263,255}},"outline")
for _,r in ipairs({
  {70,225,47,30},{91,198,58,57},{129,208,38,47},
  {210,203,52,52},{235,189,49,66},{267,212,37,43},
  {61,238,37,17},{88,221,41,34},{120,227,37,28},
  {206,226,39,29},{235,218,49,37},{273,236,44,19}
}) do rock(rim,table.unpack(r)) end
rim:ellipse(180,232,37,8,"outline",true)
rim:ellipse(180,231,28,5,"tide",true)

-- A curved jet spreads into a feathered sheet and then breaks into suds.
-- The transverse stripes follow the tangent, even where a crest curls over.
local c=s:layer("Sheets of spray")
local spraySeed=seed
local curves=require("arcane.curves")

-- A pressure trough first narrows the rising sheet, then folds the tips
-- back towards the vent. Shorter jets fall and recover a little sooner.
local function spray(c,clock)
  seed=spraySeed
  local pulse=(1-cos(clock))*.5
  local function retreat(x,y)
    local side=(x-180)/160
    local rise=(231-y)/220
    local lag=sin(clock)*pulse*(side+rise-1)
    return -side*10*pulse+3*lag, (6+12*rise)*pulse-6*lag
  end
  local water={"surf","pool","ice","haze","mist","foam"}
  local function jet(cx,cy,dx,dy,x,y,width,light)
    local phase=roll(70)
    local retreatX,drop=retreat(x,y)
    local curl=sin(clock)*sin(phase)
    x,y=x+retreatX+3*curl,y+drop*(1+.25*cos(phase))
    dx,dy=dx+.6*retreatX+curl,dy+.62*drop
    local function sample(t)
      local u=1-t
      return 180*u^3+3*cx*u*u*t+3*dx*u*t*t+x*t^3,
             231*u^3+3*cy*u*u*t+3*dy*u*t*t+y*t^3
    end
    for i=0,540 do
      local t=i/540
      local u,v=sample(t)
      local a,b=sample(t+.001)
      local len=math.sqrt((a-u)^2+(b-v)^2)
      local nx,ny=(v-b)/len,(a-u)/len
      local r=width*(.43+.92*sin(t*2.08)^2)*(1-.9*t^14)
      local m=t*61+phase
      local wave=(sin(m)+.65*cos(m*2.5)+.52*sin(m*4.2))*t*t
      r=r+wave*width*.1
      -- A ridge of water travels up each jet in advance of the crest.
      local ridge=sin(9*t+phase-2*clock)-sin(9*t+phase)
      r=r*(1+t*(.065*ridge-.09*pulse))
      for j=-round(r*2),round(r*2) do
        local k=j/2
        local q=k/(r+.5)
        local f=(q*width+sin(m*.46+q*4)*1.4+sin(m*1.1)*.55)
        local shine=sin(.91*f)+.4*sin(f*2.1+m*.4)+.48*cos(m*.72+q*5)
        local value=3.45+light-q*(nx+ny)*1.45+shine+1.4*t^6+ridge*.34*t
        if math.abs(q)>.82 then value=value+1.25 end
        c:px(round(u+nx*k),round(v+ny*k),water[math.max(1,math.min(6,round(value)))])
      end
    end
    for i=1,round(width*4) do
      local t=.61+roll(40)/100
      local u,v=sample(t)
      local factor=math.max(2,round(width*(2.3-1.6*t^8)))
      local a,b=round(u)+roll(factor)-factor//2,round(v)+roll(factor)-factor//2
      local r=roll(1+width//4)+1
      c:circle(a,b,r,"haze",true)
      c:circle(a-1,b-1,r,"foam",true)
    end
  end
  -- Air pockets trail the ends of the jets. The smaller streaks cut across
  -- the fan and separate it into different depths.
  local function streak(start,a,b,tip)
    local retreatX,drop=retreat(tip[1],tip[2])
    tip={tip[1]+retreatX,tip[2]+drop}
    b={b[1]+.65*retreatX,b[2]+.65*drop}
    local points=curves.cubic(start,a,b,tip,92)
    local far=tip[1]>180 and 1 or -1
    for i,p in ipairs(points) do
      local x,y=table.unpack(p)
      local r=roll(17)
      if i<47 or r<7 then
        c:px(x,y,"foam")
        if r<6 then c:px(x+far,y,"mist") end
        if r<3 then c:circle(x,y,1,"foam",true) end
      end
      if i>19 and r<4 then
        local k=roll(i//3)-i//6
        local u,v=x+k,y+roll(17)-8
        if v>3 and u>2 and u<357 then
          c:line(u,v,u+far*(r//2),v-r//2,r==3 and "haze" or "foam")
          if r==2 then c:px(u+far,v,"mist") end
        end
      end
    end
  end

  jet(181,104,121,33,66,34,11,-.6)
  jet(176,91,191,19,216,17,12,-.7)
  jet(201,131,229,57,288,23,13,-.3)
  jet(166,88,89,13,20,36,7,.2)
  jet(175,122,142,14,109,14,15,.1)
  jet(188,115,157,24,164,17,13,-.1)
  jet(184,103,271,23,335,19,16,.1)
  jet(178,132,215,38,245,30,19,.3)
  jet(178,102,126,60,95,58,8,1)
  jet(174,151,98,77,43,86,6,.25)
  jet(173,146,110,92,77,104,9,.5)
  jet(181,139,250,69,333,71,13,.4)
  jet(191,160,262,93,305,103,6,.2)
  jet(178,130,148,63,131,49,11,.6)
  jet(182,129,197,74,222,62,7,.75)
  jet(183,153,151,105,117,100,10,1)
  jet(179,151,217,97,253,95,13,.2)
  jet(179,172,140,126,100,128,4,.5)
  jet(178,180,224,124,266,120,5,.3)
  jet(178,176,179,128,158,105,7,1.3)

  streak({175,226},{168,150},{89,52},{12,54})
  streak({170,190},{151,69},{71,2},{27,20})
  streak({168,149},{137,58},{93,19},{70,14})
  streak({155,100},{138,33},{111,6},{90,11})
  streak({170,108},{167,60},{151,12},{121,11})
  streak({181,163},{161,78},{174,21},{193,13})
  streak({178,154},{172,88},{217,18},{244,10})
  streak({185,114},{218,47},{254,12},{295,11})
  streak({203,115},{245,45},{316,30},{337,44})
  streak({183,219},{207,119},{268,68},{347,57})
  streak({190,197},{209,111},{298,77},{335,93})
  streak({187,222},{203,159},{259,113},{290,129})
  streak({176,224},{145,137},{92,108},{54,121})
  streak({181,222},{150,156},{132,144},{105,145})
  streak({185,225},{206,167},{229,153},{260,149})
end
spray(c,0)

-- Prismatic light is strongest on the outer, windward wall of spray.
local arc=s:layer("Sunbow")
local spectrum={"blush","coral","apricot","ray","lime","spring","sky","iris","violet","pearl"}
local pale={"pink","blush","fizz","spark","mint","veil","aqua","petal","dusk","pearl"}
for x=166,332 do
  for y=44,165 do
    local distance=math.sqrt((x-330)^2+(y-249)^2)
    local t=(x-166)/166
    local k=(191-distance)/2.65
    if k>=0 and k<10 then
      local fade=math.min(1,t*3.4,(1-t)*4.5)
      local f=fade+.08*sin(x*.42+y*.52)+.08*cos(x*.71-y*.4)
      local band=1+math.floor(k)
      if f>.46 or (f>.14 and c:get(x,y) and roll(100)<f*172) then
        local colors=f>.84 and spectrum or pale
        if roll(50)~=0 then arc:px(x,y,colors[band]) end
      end
    end
  end
end
local glints=s:layer("Salt glints")
for _,p in ipairs({{191,129},{215,104},{231,92},{249,86},{270,72},{312,66},
  {74,51},{138,102},{130,27},{281,46},{211,39},{120,144},{203,176}}) do
  local x,y=table.unpack(p)
  glints:line(x-2,y,x+2,y,"foam")
  glints:line(x,y-3,x,y+3,"foam")
  glints:px(x+3,y-3,"foam")
end

local lip=s:layer("Near rim")
for _,r in ipairs({{100,240,41,15},{128,234,39,21},{186,235,42,20},{158,237,34,18}}) do
  rock(lip,table.unpack(r))
end
for _,side in ipairs({-1,1}) do
  for i=1,5 do
    local x=180+side*(20+roll(39))
    local y=231-roll(14)
    local p=curves.cubic({180,231},{180+side*15,232},{x-side*12,y-3},{x,y},45)
    for j,pos in ipairs(p) do
      if j<17 or roll(6)>1 then
        lip:px(pos[1],pos[2],i<3 and "pool" or "foam")
      end
    end
  end
end
lip:path({{157,235},{167,233},{172,234},{182,233},{195,235},{204,234}},"mist")
-- Only the inner edges of the wet lip catch reflected blue light.
lip:path({{127,226},{135,224},{145,225},{152,227},{161,229}},"ice")
lip:path({{205,231},{214,227},{228,226},{238,222}},"ice")
lip:path({{123,228},{135,225},{139,225}},"foam")
lip:path({{218,227},{225,227},{232,225}},"foam")
lip:path({{152,235},{162,234},{168,235},{173,234},{186,234},{194,236}},"pool")
lip:path({{178,235},{174,237},{171,237},{169,240},{166,241},{164,247}},"ice")
lip:path({{189,235},{185,239},{185,242},{183,246}},"mist")
lip:path({{153,235},{148,237},{145,240},{142,241}},"haze")
lip:line(164,249,163,252,"mist")
lip:line(182,248,182,249,"ice")

-- Light and stone stay registered to the first cel. Pin the spray at
-- the throat below the highest stone, including spray gaps over basalt.
for frame=2,12 do
  s:cel("Basalt throat",frame):copy_from(rim)
  s:cel("Sunbow",frame):copy_from(arc)
  s:cel("Salt glints",frame):copy_from(glints)
  s:cel("Near rim",frame):copy_from(lip)
  local sheet=s:cel("Sheets of spray",frame)
  spray(sheet,(frame-1)*math.pi/6)
  for y=189,255 do
    for x=0,359 do sheet:px(x,y,c:get(x,y)) end
  end
end
s:duration(200)
s:tag("Loop",1,12)
return s

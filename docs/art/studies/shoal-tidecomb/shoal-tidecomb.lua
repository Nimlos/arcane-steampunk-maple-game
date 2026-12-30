-- Shoal Tidecomb. Proposed freshwater machine of the drowned causeway.
-- 112 x 86, track contact just above (56,76). Host supplies 23 px of travel.
local palette = require("palette")
for _,swatch in ipairs({
  {"navy","#25233b"},{"blue","#394765"},{"slate","#647b91"},{"sky","#bddde4"},
  {"reef","#12475d"},{"teal","#087b80"},{"surf","#44c7be"},{"pearl","#eff1de"},
  {"coral","#fa6139"},{"salmon","#ffae78"},{"brick","#b42f28"},
  {"cream","#fff2cb"},{"white","#fffde9"},{"ochre","#975129"},{"honey","#df8a30"},
  {"gold","#ffce55"},{"light","#ffed90"},
  {"grape","#331552"},{"mana","#6c24ab"},
  {"lilac","#c987f9"}
}) do palette[#palette+1]=swatch end
local s=px.sprite{w=112,h=86,palette=palette}
local function round(x) return math.floor(x+.5) end
local ink="outline"
local function draw(c,k)
  local dx,dy=0,0
  local function points(...)
    local a,pts={...},{}
    for i=1,#a,2 do pts[#pts+1]={round(dx+a[i]),round(dy+a[i+1])} end
    return pts
  end
  local function p(col,...) c:poly(points(...),col) end
  local function l(col,...) c:path(points(...),col) end
  local function b(col,x,y,w,h) c:fill(x+dx,y+dy,w,h,col) end
  local function o(col,x,y,r,h) c:ellipse(dx+x,dy+y,r,h or r,col,true) end
  local function cap(x,y)
    o(ink,x,y,2)
    o("honey",x,y,1)
    b("cream",x-1,y-1,2,1)
  end

  -- Ridged shell charms cast in glazed porcelain.
  local function shell(x,y)
    p("brick",x-5,y-2,x-5,y-5,x-3,y-7,x,y-8,x+4,y-7,x+5,y-3,x+1,y+1,x-1,y+1)
    p("salmon",x-5,y-3,x-4,y-6,x,y-8,x+4,y-6,x+4,y-4,x,y)
    for i=-1,1 do
      l("coral",x,y,x+3*i,y-6)
      l("white",x-1,y-2,x+3*i-1,y-6)
    end
    b("cream",x-1,y,3,1)
  end

  -- Continuous belt. Return shoes travel forward, contact shoes backward.
  local phase=k.roll or 0
  b("navy",23,57,41,17)
  for _,x in ipairs({23,64}) do o("navy",x,66,8) end
  for i=0,39,8 do
    b("slate",21+i+phase%8,58,6,2)
    b("blue",21+i+(-phase)%8,72,6,3)
    b("slate",21+i+(-phase)%8,72,5,1)
  end
  for _,x in ipairs({23,37,50,64}) do
    o(ink,x,66,6)
    o("slate",x,66,5)
    o("blue",x,67,4)
    for i=0,3 do
      local a=i*math.pi/2+phase*math.pi/16
      l("navy",x,66,x+4*math.cos(a),66+4*math.sin(a))
    end
    cap(x,66)
  end
  for _,x in ipairs({15,71}) do
    b("slate",x,63,2,4)
    b("blue",x,69,2,2)
  end
  dx,dy=k.shift or 0,k.bob or 0
  -- Shell plates sweep over a brass-collared exhaust.
  b("navy",32,18,10,19)
  b("slate",33,19,3,13)
  b("ochre",30,16,14,5)
  b("gold",30,16,11,3)
  b("light",31,16,5,2)
  l(ink,31,20,42,20)
  p("navy",12,49,26,40,66,39,75,47,70,59,15,59)
  p("reef",20,46,26,32,38,23,56,21,68,25,74,34,72,48,66,54,24,54)
  p("sky",23,43,27,32,39,23,56,21,65,24,71,29,60,44,27,48)
  p("pearl",25,39,27,32,39,23,56,21,65,24,64,33,49,39)
  p("white",28,34,34,27,41,23,55,21,65,24,50,25,37,30)
  p("teal",31,44,37,30,45,22,51,22,43,30,37,45)
  p("coral",40,44,46,30,54,22,59,22,51,30,46,45)
  l("salmon",49,28,54,23,57,23)
  l("surf",38,30,45,23,48,23)
  shell(48,22)
  shell(58,21)
  p(ink,8,51,15,46,38,46,43,54,69,54,72,59,11,59)
  p("teal",9,51,15,47,37,47,40,54,13,57)
  l("coral",9,51,16,48,36,48)
  p("coral",19,49,24,49,20,56,15,56)
  p("white",27,49,32,49,28,56,23,56)
  l("honey",12,57,34,56)
  -- Side reservoir. The meniscus rolls under the glass.
  b("navy",12,26,19,22)
  b("sky",14,27,15,17)
  b("slate",17,27,12,16)
  for x=14,28 do
    local h=33+round(1.3*math.sin(x*.32+k.wave))
    b("grape",x,h,1,44-h)
    b("mana",x,h,1,4)
    b("lilac",x,h,1,1)
  end
  b("rune_l",15,29,2,8)
  b("lilac",15,38,1,3)
  b("white",17,29,2,2)
  b("lilac",24,38,2,2)
  for _,y in ipairs({24,44}) do
    b(ink,11,y,21,5)
    b("ochre",12,y+1,19,3)
    b("honey",12,y+1,15,2)
    b("light",14,y+1,5,2)
  end

  -- Cyclops aperture inset into the shell under the porcelain visor.
  local eye=k.eye or 6
  o(ink,65,37,12,13)
  o("ochre",65,36,11)
  o("gold",64,35,10)
  o("navy",66,36,9,10)
  o(ink,67,36,8)
  if eye>0 then
    o("honey",68,36,6,eye)
    o("gold",69,35,5,math.max(1,eye-1))
    o("light",70,35,3,math.max(1,eye-2))
    b("white",66,35-eye//2,3,2)
  else
    l("blue",61,37,72,37)
  end
  p("reef",52,30,58,24,68,24,75,28,77,32,69,30,55,31)
  p("pearl",54,29,59,24,67,24,74,27,76,30,67,28)
  l("white",57,27,60,25,67,25,71,26)

  -- A chain hangs below the lifting spar and winds into the side drum.
  local x,y=k.x-dx,k.y-dy
  local ex,ey=74,round(50+(y-50)*.24)
  local function link(t)
    return 47+(ex-47)*t,53+(ey-53)*t+4*t*(1-t)*k.sag
  end
  for i=1,8 do
    local ax,ay=link((i-1)/8)
    local bx,by=link(i/8)
    for j=-1,1 do l(ink,ax,ay+j,bx,by+j) end
    l(i%2==0 and "gold" or "ochre",ax,ay,bx,by)
    if i%2==0 then l("light",ax,ay-1,bx,by-1) end
  end
  -- The outer hydraulic rod extends as the elbow folds back.
  local function spar(ax,ay,bx,by,col,r,offset)
    local h=math.sqrt((bx-ax)^2+(by-ay)^2)
    local a,b=(ay-by)/h,(bx-ax)/h
    local u,v=ax+a*offset,ay+b*offset
    local m,n=bx+a*offset,by+b*offset
    p(col,u-a*r,v-b*r,m-a*r,n-b*r,m+a*r,n+b*r,u+a*r,v+b*r)
  end
  spar(ex,ey,x,y,ink,4,0)
  spar(ex,ey,x,y,"slate",3,0)
  spar(ex,ey,x,y,"sky",1,-2)
  spar(ex,ey,x,y,"blue",1,2)
  spar(47,50,ex,ey,ink,5,0)
  spar(47,50,ex,ey,"teal",4,0)
  spar(47,50,ex,ey,"pearl",2,-1)
  spar(47,50,ex,ey,"coral",.5,-3)
  o(ink,ex,ey,5)
  o("ochre",ex,ey,4)
  o("gold",ex-1,ey-1,3)
  cap(ex,ey)
  o(ink,46,50,11)
  o("ochre",46,50,10)
  o("gold",45,49,9)
  o("navy",46,50,8)
  for i=0,5 do
    local a=i*math.pi/3+y*.17
    l("honey",46,50,46+7*math.cos(a),50+7*math.sin(a))
  end
  o("ochre",46,50,5)
  o("gold",45,49,4)
  cap(46,50)

  -- Short blunt scoops sweep under shells, with a bright rolled lip.
  dx,dy=k.x,k.y
  for i=-12,12,8 do
    local j=i+k.tilt
    for h=4,11 do
      local u=i+round((h-4)*k.tilt/7)
      b(ink,u-3,h,7,1)
      b("ochre",u-2,h,5,1)
      if h>5 then b("gold",u-2,h,3,1) end
      if h>6 then b("cream",u-2,h,1,1) end
    end
    o(ink,j,11,3)
    o("honey",j,11,2)
    b("gold",j-2,10,3,2)
    b("cream",j-2,10,1,2)
  end
  b(ink,-15,-3,31,8)
  b("ochre",-15,-2,31,6)
  b("gold",-15,-2,30,4)
  b("light",-14,-2,23,1)
  b("cream",-13,-2,6,2)
  o(ink,0,-1,6)
  o("ochre",0,-1,5)
  o("gold",-1,-2,4)
  cap(0,-1)
  b("reef",-14,0,29,4)
  for _,i in ipairs({-14,-8,5,11}) do
    p("coral",i,0,i+3,0,i+1,3,i-2,3)
  end
  b("light",-12,-2,7,1)
  shell(0,1)
  c:outline(ink)
end

-- Comb pivot, chain slack, tooth offset, spring compression, recoil and shutter.
local function key(x,y,sag,tilt,bob,shift,eye,width)
  return {x=x,y=y,sag=sag,tilt=tilt,bob=bob,shift=shift,eye=eye,width=width}
end
local clips={
  {"idle",150,{
    key(91,51,14,0,0),key(91,50,13,0,0),key(90,49,13,0,-1),
    key(90,49,14,1,-1),key(91,50,15,1,0),key(91,52,15,0,1,0,2),
    key(91,53,14,-1,1),key(91,52,14,-1,1),
  }},
  {"patrol",100,{
    key(91,53,13,-1,1),key(91,52,14,-2,0),key(90,50,15,-2,-1),
    key(90,50,14,-1,0),key(91,52,13,0,1),key(91,53,13,-1,0),
    key(91,51,14,-2,-1),key(90,50,14,-2,0),
  }},
  {"turn",100,{
    key(91,51,14,0,0),key(89,48,13,1,1,0,5,.85),key(85,44,11,3,2,1,3,.56),
    key(85,44,11,-3,2,1,3,.56),key(90,49,12,-2,-1,0,5,.85),key(91,52,14,-1,0),
  }},
  {"pursuit",50,{
    key(93,56,10,-3,2,2,4),key(93,54,12,-3,0,2,4),key(92,51,13,-2,-1,2,4),
    key(92,52,13,-1,0,2,4),key(93,55,12,-2,2,2,4),key(93,56,10,-3,1,2,4),
    key(93,53,12,-3,-1,2,4),key(92,52,13,-2,0,2,4),
  }},
  {"hurt",50,{
    key(89,43,12,2,-1,-3,1),key(86,35,8,4,-3,-5,0),key(87,37,10,5,-2,-4,0),
    key(90,48,14,2,0,-2,2),key(91,55,14,-2,2,0,4),
  }},
  {"defeat",100,{
    key(90,40,11,3,-2,-3,2),key(86,36,9,5,-3,-5,0),key(86,46,11,4,2,-5,2),
    key(87,60,9,-2,8,-3,0),key(88,56,10,-4,5,-2,0),key(87,60,9,-3,9,-3,0),
    key(87,60,9,-1,10,-3,0),key(87,60,9,0,10,-3,0),
  }},
  -- Shell Rake. Draw the bar in under the drive drum as the treads creep.
  -- Extend low. The leading lip touches x99 at 700 ms (43 px + 23 host).
  {"attack",100,{
    key(90,53,13,-1,1),key(84,56,12,-3,2,-1,5),key(74,58,10,-5,3,-2,4),
    key(64,59,8,-6,4,-3,3),key(59,60,7,-6,5,-4,2),key(60,60,6,-5,4,-2,2),
    key(70,60,6,-3,2,0,3),key(83,60,7,0,3,3,4),key(87,60,9,2,4,3,3),
    key(89,58,11,3,2,1,5),key(91,53,14,1,-1),key(91,50,15,0,-1),
  }},
}
local spin={0,1,2,3,4,7,14,23,26,27,27,27}
local frame=0
for _,clip in ipairs(clips) do
  local name,hold,keys=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first=frame+1
    for i,k in ipairs(keys) do
      frame=frame+1
      k.wave=(i-1)*math.pi/4
      if name=="attack" then k.roll=spin[i] end
      if name=="patrol" or name=="pursuit" then k.roll=(i-1)*4 end
      local face=name=="turn" and i>3 and -dir or dir
      local c=s:cel("crawler",frame)
      draw(c,k)
      if face<0 or k.width then
        c:map(function(x,y)
          local src=56+round((x-56)*face/(k.width or 1))
          return c:get(src,y) or false
        end)
      end
      s:duration(frame,hold)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s

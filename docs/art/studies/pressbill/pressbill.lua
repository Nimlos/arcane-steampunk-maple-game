-- Pressbill, a cider mill on the Tidecomb crawler chassis. Side view at 112 x 86.
-- 112 x 86, track contact just above (56,76). The host supplies the spray.
local palette = require("palette")
for _,swatch in ipairs({
  {"navy","#25233b"},{"blue","#394765"},{"slate","#647b91"},{"sky","#bddde4"},
  {"wine","#761e38"},{"rust","#ad2933"},{"red","#e53c2b"},{"coral","#ff7347"},
  {"cream","#fff2cb"},{"white","#fffde9"},{"ochre","#975129"},{"honey","#df8a30"},
  {"gold","#ffce55"},{"light","#ffed90"},{"sea","#0c4944"},{"kelp","#158455"},
  {"mint","#59cf71"},{"lime","#ccf275"},{"grape","#331552"},{"mana","#6c24ab"},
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
  -- Counterweight shaped like an orchard apple. Its leaf is a spring vane.
  local v=k.vane or 0
  l(ink,38,31,37,22,32,17)
  l("ochre",39,31,38,21,34,17)
  p("sea",38,24,41,17+v,48,13+v,57,14+v,51,21+v,44,24+v)
  p("mint",38,23,42,17+v,48,13+v,56,14+v,46,19+v)
  l("lime",41,19+v,47,15+v,52,14+v)
  l("kelp",40,23,47,19+v,51,18+v)
  p("navy",10,48,22,39,65,41,73,55,67,61,15,61)
  p("wine",14,41,21,29,30,25,39,27,48,24,56,28,61,45,52,55,21,54)
  p("red",15,40,22,29,30,25,39,27,48,24,55,27,51,40,39,48,23,49)
  p("coral",20,36,23,29,30,25,38,27,29,29)
  l("cream",24,30,28,28,31,28)
  l("coral",40,28,48,25,51,26)
  p("rune_d",9,47,31,44,48,50,59,57,14,57)
  p("rune",10,47,30,45,45,50,16,51)
  l("rune_l",11,47,23,46)
  l("honey",11,53,22,54,39,54)
  for x=15,23,4 do l(ink,x,50,x+2,55) end
  -- Side reservoir. The meniscus rolls under the glass.
  b("navy",12,32,19,16)
  b("sky",14,33,15,11)
  b("slate",17,33,12,10)
  for x=14,28 do
    local h=37+round(1.3*math.sin(x*.32+k.wave))
    b("grape",x,h,1,44-h)
    b("mana",x,h,1,4)
    b("lilac",x,h,1,1)
  end
  b("rune_l",15,34,2,8)
  b("lilac",15,38,1,3)
  b("white",17,34,2,2)
  b("lilac",24,38,2,2)
  for _,y in ipairs({29,44}) do
    b(ink,11,y,21,5)
    b("ochre",12,y+1,19,3)
    b("honey",12,y+1,15,2)
    b("light",14,y+1,5,2)
  end
  -- Brass worm drive exposed when the head lifts.
  local lift=k.lift or 0
  local tip=k.tip or 0
  b(ink,53,37+lift,15,24-lift)
  b("blue",54,38+lift,12,22-lift)
  for y=56,39+lift,-5 do
    l("ochre",54,y,66,y-3)
    l("gold",54,y-1,65,y-4)
    l("light",55,y-2,58,y-3)
  end
  -- Fixed lower tray and drainage channels.
  dx,dy=dx+tip,k.tray or 0
  p("ochre",55,61,69,61,73,63,102,63,101,68,95,71,73,71,64,68)
  p("honey",71,64,102,64,100,67,95,69,75,69)
  b("gold",69,63,33,3)
  b("light",72,63,26,1)
  for x=77,96,5 do b("ochre",x,66,2,3) end
  -- Sliding head carries the upper plate.
  dy=lift
  p("wine",43,41,46,30,55,23,68,23,76,29,79,41,72,49,54,50)
  p("red",44,37,46,30,55,23,68,23,76,29,71,40,51,43)
  p("coral",47,32,55,24,67,23,72,26,59,26)
  l("cream",52,27,56,25,63,24)
  p("rune_d",42,39,54,34,70,44,62,54,46,50)
  p("rune",43,39,54,34,64,41,49,43)
  l("rune_l",44,39,54,35)
  p("ochre",60,45,76,39,82,45,98,46,103,49,103,53,66,53)
  p("honey",65,45,76,40,82,45,98,46,102,49,73,49)
  p("gold",75,41,82,45,97,46,100,48,72,47)
  b("light",83,46,11,1)
  b(ink,78,45,3,2)
  b("gold",70,51,33,2)
  b("light",89,51,8,2)
  o(ink,62,49,6)
  o("honey",62,49,5)
  o("light",61,48,4)
  o("ochre",62,49,3)
  cap(62,49)
  -- Cyclops aperture inset into the shell under the red visor.
  local eye=k.eye or 6
  o(ink,65,37,11,11)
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
  p("wine",50,30,58,26,68,26,78,31,76,34,64,30)
  p("red",50,29,58,25,68,25,78,31,67,29)
  l("coral",55,27,62,25,68,26)
  l("cream",55,27,60,26)
  dx,dy=k.shift or 0,k.bob or 0
  o(ink,43,48,11)
  o("ochre",43,48,10)
  o("gold",42,47,9)
  o("rune_d",43,48,8)
  for i=0,3 do
    local a=i*math.pi/2+k.wave
    local x,y=round(43+7*math.cos(a)),round(48+7*math.sin(a))
    l("navy",43,49,x,y+1)
    l("rune",43,48,x,y)
    if i==0 then cap(x,y) end
  end
  o(ink,43,48,4)
  o("honey",43,48,3)
  cap(43,48)
  c:outline(ink)
end

-- Lift and tray are independent vertical offsets. A short horizontal
-- slide lets the guide and the tray move together without shifting the tracks.
local function key(lift,bob,vane,eye,tip,tray,width)
  return {lift=lift,bob=bob,vane=vane,eye=eye,tip=tip,tray=tray,width=width}
end
local clips={
  {"idle",150,{
    key(0,0,0),key(-1,0,1),key(-2,-1,1),key(-2,-1,0),
    key(-1,0,-1),key(0,0,-2,1),key(1,1,-1,4),key(1,1,0),
  }},
  {"patrol",100,{
    key(2,1,-2),key(1,0,0),key(-1,-1,1),key(0,0,1),
    key(2,1,-1),key(1,0,-2),key(-2,-1,0),key(-1,0,1),
  }},
  {"turn",100,{
    key(0,0,0),key(-3,1,2,4,-2,0,.84),key(-6,2,3,2,-4,-1,.54),
    key(-6,2,-2,3,-4,-1,.54),key(-2,-1,-3,5,-2,0,.84),key(1,0,-1),
  }},
  {"pursuit",50,{
    key(5,2,-3,3,2),key(4,1,-1,3,2),key(1,-1,2,4,2),key(2,0,0,4,2),
    key(5,2,-2,3,2),key(4,1,-3,3,2),key(1,-1,0,4,2),key(2,0,1,4,2),
  }},
  {"hurt",50,{
    key(-4,-1,2,1,-2),key(-10,-3,5,0,-5),key(-7,-2,3,0,-4),
    key(0,0,-1,1,-2),key(3,2,-3,4),
  }},
  {"defeat",100,{
    key(-5,-1,2,2,-1),key(-9,-3,5,0,-3),key(0,1,2,2,-2),
    key(12,7,-4,0,-2,3),key(6,4,-2,0,-2,2),key(12,8,2,0,-2,3),
    key(12,9,5,0,-2,3),key(12,9,5,0,-2,3),
  }},
  -- Open the screw and stall at full height before the plates meet at
  -- 700 ms. The loaded press compresses the suspension for two poses.
  {"attack",100,{
    key(4,2,-1,4),key(-2,1,-2,5,1),key(-10,0,2,6,2),
    key(-16,-1,3,6,2),key(-19,-2,2,5,2),key(-19,-2,0,2,2),
    key(-9,0,-3,1,2),key(12,4,-5,1,2,3),key(10,2,3,3,2,1),
    key(6,0,4,5,1),key(1,-1,2,6),key(-1,0,-1,6),
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local name,hold,keys=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first=frame+1
    for i,k in ipairs(keys) do
      frame=frame+1
      k.wave=(name=="defeat" and math.min(i,7) or i-1)*math.pi/4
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

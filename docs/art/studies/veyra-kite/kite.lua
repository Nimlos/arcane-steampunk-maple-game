-- Letter koi, 192 × 112 in profile. The bridle dips as the breeze eases.
-- Visual target: veyra-v3
local palette = {table.unpack((require("palette")))}
for _, swatch in ipairs({
  {"ink","#241e39"}, {"wine","#551e42"}, {"shade","#942041"},
  {"dark","#bf1837"}, {"red","#ec2341"}, {"silk","#ff4740"},
  {"rose","#ff8164"}, {"blush","#ffbc84"},
  {"copper","#a85229"}, {"bronze","#d97a24"}, {"amber","#fba825"},
  {"gold","#ffda58"}, {"lemon","#fff399"}, {"sun","#ffffdf"},
  {"navy","#1b224d"}, {"blue","#105da2"}, {"drop","#26a9df"},
  {"fold","#989dc4"}, {"paper","#ffe5ce"},
}) do palette[#palette+1] = swatch end
local motion = require("arcane.motion")
local s = px.sprite{w=192,h=112,palette=palette}
local sin, tau = math.sin, 2*math.pi
local function round(x) return math.floor(x+.5) end

-- Draw the silk flat with its mouth at (4,24) before the gust.
local flat = px.sprite{w=80,h=50,palette=palette}:layer("pattern")
local function points(...)
  local p,coords = {},{...}
  for i=1,#coords,2 do p[#p+1]={4+coords[i],24+coords[i+1]} end
  return p
end
local function panel(colour,...) flat:poly(points(...),colour) end
local function seam(colour,...) flat:path(points(...),colour) end

-- The kite maker cut the dorsal and the two forks with pinking shears.
-- Each red panel has a narrow gold tape folded over its leading edge.
panel("wine", 9,-10,17,-16,26,-20,35,-20,31,-17,39,-17,35,-14,40,-14,35,-7)
panel("dark", 11,-10,18,-16,26,-19,33,-19,29,-16,37,-16,33,-13,38,-13,35,-9)
panel("amber", 12,-11,18,-16,26,-19,33,-19,24,-16,20,-11)
seam("lemon", 13,-12,19,-16,26,-19,32,-19)
seam("silk", 20,-12,23,-15,28,-17)
seam("gold", 23,-12,27,-15,35,-16)
seam("rose", 30,-11,34,-13,36,-13)

panel("shade", 39,-5,48,-7,57,-12,64,-14,69,-14,64,-10,60,-4,55,-1,
               60,5,66,8,61,9,55,8,45,3,39,3)
panel("red", 42,-5,49,-7,57,-12,64,-14,69,-14,60,-8,55,-3,49,0)
panel("rose", 45,-5,51,-8,57,-12,64,-14,67,-14,57,-10,53,-7)
panel("gold", 50,-8,59,-13,64,-14,69,-14,58,-11)
seam("sun", 57,-12,64,-14,67,-14)
panel("silk", 47,-1,55,-5,62,-10,57,-4,51,-1)
seam("lemon", 56,-5,60,-9,63,-10)
panel("wine", 44,0,49,-2,55,-2,54,-1,50,0)
panel("dark", 46,1,55,1,61,6,66,8,58,7)
panel("rose", 48,1,54,1,60,5,56,4)
panel("red", 45,1,57,6,62,7,66,8,56,8,46,3)
seam("amber", 55,3,61,7,66,8)
seam("gold", 57,4,61,7)

-- The shadow of the red silk turns cool across the cream belly.
panel("shade", 0,-8,8,-11,13,-12,24,-12,34,-10,45,-6,48,-6,50,-2,
               47,2,34,8,23,11,11,11,0,8)
panel("red", 0,-8,8,-11,13,-12,24,-12,34,-10,45,-6,47,-6,49,-3,
             42,0,33,3,22,6,12,8,1,5)
panel("silk", 1,-8,8,-11,13,-12,24,-12,34,-10,45,-6,23,-4,4,1)
seam("rose", 2,-8,9,-11,14,-12,24,-12,33,-10,42,-7)
panel("rose", 3,-8,9,-10,21,-11,29,-10,35,-9,16,-9,5,-6)
seam("blush", 4,-8,10,-10,15,-11,22,-11)
seam("sun", 7,-9,10,-10,13,-10)
panel("fold", 2,4,9,5,17,6,29,5,42,1,47,1,34,8,22,11,12,11,2,8)
panel("paper", 1,3,12,5,16,6,30,5,41,2,44,2,33,6,21,10,11,10,2,7)
panel("sun", 2,3,10,4,17,6,10,8,3,6)
seam("lemon", 6,8,12,9,17,9)
seam("wine", 32,5,44,0,47,0)

-- Curved bands of hand-painted scales. Leave the mask around the eye
-- unbroken and tighten the repeat as the silk tapers.
local function scale(x,y,light,edge,shadow)
  panel(shadow,x,y-2,x+3,y-1,x+4,y,x+3,y+2,x+1,y+3,x,y+3,x+2,y)
  seam(edge,x,y-2,x+2,y-2,x+3,y,x+2,y+2,x,y+2)
  seam(light,x,y-2,x+1,y-2,x+2,y-1)
end
for _,x in ipairs({22,29,36}) do
  scale(x,-5,"lemon","gold","dark")
end
for _,x in ipairs({19,26,33,40}) do
  scale(x,x>=33 and -1 or 0,"gold","amber","shade")
end
seam("lemon",42,-6,44,-5,44,-3,43,-2)
seam("gold",46,-5,47,-3,46,-1)
seam("wine",48,-5,49,-3,48,-1)

-- The crescent on the mask slopes back into the seam of the side fin.
panel("wine", 15,-11,19,-9,22,-6,22,-2,19,3,15,7,12,6,17,2,19,-5)
panel("gold", 14,-11,18,-9,21,-6,21,-2,19,2,15,6,11,6,16,2,18,-3,17,-7)
seam("sun", 14,-11,17,-9,19,-6,19,-2,17,2,14,4)
seam("lemon",17,-8,18,-5,18,-2,16,2)
seam("dark", 13,4,16,1,17,-3,16,-7)
seam("blush", 5,2,8,4,12,4)
flat:grid(9,16,{
  "....www.....",
  "..wwyywww...",
  ".wyLLLgggw..",
  "wyLpppLggaw.",
  "wLiWiipLgaaw",
  "wLiWiipLgaaw",
  "wLiinnpLgacw",
  "wgpnnbLgaacw",
  ".waLLggaacw.",
  "..wcaaaccw..",
  "...wwwwww...",
}, {w="wine",y="lemon",L="sun",g="gold",a="amber",c="bronze",
    p="navy",i="outline",W="sun",n="blue",b="drop"})

-- A swept fin over the lower panel. Its long point hangs free of the body.
panel("wine", 16,4,20,1,25,1,31,4,33,7,39,13,31,12,33,15,26,13,20,10)
panel("bronze", 17,4,21,2,25,2,30,5,33,8,37,12,29,10,31,14,25,12,20,9)
panel("amber", 17,4,21,2,25,2,30,5,36,11,24,7,30,13,22,9)
panel("gold", 18,4,21,2,25,2,30,5,35,10,24,6,20,5,26,10,21,8)
seam("lemon",18,4,21,2,25,2,30,5,33,8)
seam("sun",19,4,22,3,25,3)
seam("lemon",19,5,23,6,29,8)
seam("copper",20,6,26,10,31,11)

-- The rigid brass ring holds the mouth open against the flying line.
flat:grid(1,16,{
  "..wwww.",
  ".wLfgaw",
  ".whyLgw",
  "wLiwLgw",
  "wgiiLgw",
  "wgiiygw",
  "wainnaw",
  "wainnaw",
  "wainnaw",
  "wainnaw",
  "wainnaw",
  "wcinnaw",
  "wcinoaw",
  "wciyoaw",
  ".wiyocw",
  ".wayocw",
  "..wwww.",
},{w="wine",L="sun",f="lemon",g="gold",h="bronze",a="amber",
   c="copper",o="bronze",i="outline",y="lemon",n="navy"})

-- A letter swings beneath the bridle on a short loop. The weight of
-- the seal keeps the envelope upright as the silk lifts away.
local function mail(c,x,y)
  c:grid(x-8,y,{
    "WWWWWWWWWWWWWWWWW",
    "gWWWWWWWWWWWWWWWg",
    "pggyyyyyyyyyyyggp",
    "pppggpppppppggppp",
    "pppppggbbbggppppp",
    "pppppfbLrrbfppppp",
    "ppppggbrrdbggpppp",
    "ppggpfbdddbfpggpp",
    "ggppppfbbbfppppgg",
    "fffffffrfrfffffff",
    "gggggggbgbggggggg",
  },{W="sun",y="lemon",p="paper",g="leather",f="fold",
     b="wine",L="blush",r="silk",d="red"})
end

local function rig(c,u,v,t)
  local sway=6+round(2.5*sin(tau*(t-.24))+.65*sin(2*tau*(t+.12)))
  local mx,my=u+sway,v+round(math.sqrt(14^2-sway^2))
  mail(c,mx,my)
  c:outline("ink")
  for _,dx in ipairs({-5,5}) do
    c:line(u,v,mx+dx,my-1,"ink")
    c:line(u+1,v,mx+dx+1,my-1,dx<0 and "lemon" or "bronze")
  end

  -- Keep the gold core between dark edges over blue and ivory stone.
  for i=8,u do
    local j=round(104+(v-104)*(i-8)/(u-8))
    if i>8 then c:fill(i,j-1,1,3,"ink") end
    c:px(i,j,i<17 and "sun" or i<34 and "lemon" or "gold")
  end
  for _,dy in ipairs({-9,5}) do
    c:line(u,v+1,u+13,v+dy+1,"ink")
    c:line(u,v,u+13,v+dy,dy<0 and "lemon" or "amber")
  end
  c:grid(u-3,v-3,{
    "..iii..",
    ".iLggi.",
    "iLlaabi",
    "igaiobi",
    "igoobbi",
    ".ibbbi.",
    "..iii..",
  },{i="ink",L="sun",l="lemon",g="gold",a="amber",o="bronze",b="copper"})
end

local function dip(t)
  return 7*sin(tau*t)+1.8*sin(tau*2*t+.2)
end
local function pose(f,t)
  local c=s:cel("Kite",f)
  -- The knot moves on an arc about the post eye, keeping the line taut.
  local v=45+round(dip(t))
  local u=8+round(math.sqrt(103^2-(104-v)^2))
  local x=u+15

  -- Hold the hoop and eye still relative to the knot. Two ripples pass
  -- along the sleeve per dip. The lower fork catches the gust last.
  for i=-3,69 do
    local depth=math.max(0,i-15)/54
    local lag=math.max(0,i-54)/15
    local function height(delay)
      local ripple=6*depth^1.7*sin(tau*(2*t-depth-delay))
      return 43+round(dip(t-.15*depth)+ripple)
    end
    local upper,lower=height(0),height(.15*lag)
    for j=-20,15 do
      local tone=flat:get(i+4,24+j)
      if tone then c:px(x+i,(j>=0 and lower or upper)+j,tone) end
    end
  end
  rig(c,u,v,t)
end
for f=1,24 do pose(f,motion.phase(f,24)) end
s:duration(100)
s:tag("Kite",1,24)
return s

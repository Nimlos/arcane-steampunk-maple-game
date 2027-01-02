-- Veyra's fixed lift span. 640 × 104 side elevation, sun on the left,
-- cool light reflected up the pistons from the cataracts.
-- Visual target: veyra-v3
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"ink","#25192d"},    {"plum","#45243a"},    {"wine","#713039"},
  {"umber","#87422a"},  {"bronze","#aa5320"},  {"copper","#d87522"},
  {"amber","#f99b21"},  {"gold","#ffbf2c"},    {"honey","#ffda57"},
  {"wax","#fff396"},    {"sun","#fffce3"},
  {"pitch","#1e203c"},  {"navy","#293155"},    {"steel","#44466b"},
  {"slate","#61779d"},  {"alloy","#a67867"},   {"dusk","#c2824c"},
  {"straw","#f6ba62"},  {"patina","#8db5df"},  {"ice","#c1faff"},
}) do palette[#palette+1]=colour end
local s=px.sprite{w=640,h=104,palette=palette}
local c=s:cel("terrain",1)
local metal=require("arcane.materials")
local brass={"umber","bronze","copper","amber","gold","wax"}

local function bands(x,y,w,tones)
  for i,tone in ipairs(tones) do c:fill(x,y+i-1,w,1,tone) end
end
local function flutes(x,y,h,tones)
  for i,tone in ipairs(tones) do c:fill(x+i-1,y,1,h,tone) end
end

-- A split cuff grips the shaft. Its rolled lip throws a short shadow.
local function cuff(x,y,r)
  c:fill(x-r+1,y,2*r-1,7,"ink")
  c:fill(x-r,y+1,2*r+1,5,"ink")
  c:fill(x-r+3,y+7,2*r-5,1,"pitch")
  bands(x-r+1,y+1,2*r-1,{"straw","bronze","copper","copper","umber"})
  c:fill(x-r+2,y+1,r,1,"honey")
  c:fill(x-3,y+1,3,1,"wax")
  c:fill(x-3,y+2,5,3,"amber")
  c:fill(x-2,y+2,1,3,"honey")
  c:fill(x-3,y+5,4,1,"bronze")
  c:fill(x+2,y+2,r-3,3,"umber")
  c:fill(x+r-2,y+2,1,3,"dusk")
  if r>10 then
    c:fill(x-r+6,y+2,2,3,"gold")
    c:fill(x-r+7,y+2,1,2,"wax")
    c:fill(x+4,y+2,4,3,"bronze")
    c:fill(x+4,y+2,4,1,"copper")
    c:fill(x+4,y+5,6,1,"wine")
    metal.rivet(c,x+5,y+2,brass,true)
  end
  for _,u in ipairs({-r+3,r-5}) do
    c:fill(x+u,y+2,3,3,"plum")
    c:fill(x+u,y+2,2,2,u<0 and "amber" or "bronze")
    c:px(x+u,y+2,u<0 and "sun" or "straw")
  end
end

-- The first three rods slide into the moving jaw and its two sockets.
-- Keep the shoulders below the sockets even at the bottom of their travel.
local function ram(x,ring,lower)
  flutes(x-6,10,94,{"ink","steel","slate","pitch","bronze","gold","straw",
    "copper","wine","pitch","steel","navy","ink"})
  flutes(x-5,10,ring-10,{"navy","steel","pitch","umber","dusk","bronze",
    "wine","plum","navy","steel","navy"})
  c:fill(x-4,ring-5,1,4,"slate")
  c:fill(x-1,ring-5,1,5,"amber")
  c:fill(x,ring-3,1,3,"gold")
  c:fill(x-1,ring-4,1,2,"honey")
  c:fill(x-5,ring+10,1,12,"patina")
  c:fill(x-1,ring+9,1,6,"wax")
  c:fill(x,ring+14,1,6,"honey")
  c:fill(x+4,ring+13,1,7,"slate")
  c:fill(x-2,lower-7,1,5,"copper")
  c:fill(x-1,lower-6,1,6,"honey")
  c:fill(x+1,lower-5,1,5,"straw")
  cuff(x,ring,8)
  cuff(x,lower,8)
end

-- Cast webs taper into the neck above each narrow ram. The lip is in
-- direct sun on the left, while the far rib picks up warm reflected light.
local short={31,27,23,20,18,16,14,13,12,11,10,9,9,8,8,7}
local wide={46,39,34,30,26,23,20,18,16,14,13,12,11,10,9,8,8,7}
local long={56,48,42,37,33,30,27,24,22,20,18,17,16,15,14,13}
local function knee(x,left,right)
  local broad=left==long
  local function wing(d,reach)
    local function run(y,a,b,tone)
      c:fill(x+(d<0 and -b or a),y,b-a+1,1,tone)
    end
    for i,r in ipairs(reach) do
      local y=i+9
      local a,b,h=reach[i+1] or 7,reach[i+2] or 7,reach[i+3] or 7
      run(y,6,r,"ink")
      run(y,6,a,i<3 and "plum" or "bronze")
      run(y,6,b,i<3 and "umber" or d<0 and "gold" or "copper")
      run(y,6,h,i<3 and "pitch" or "steel")
      c:px(x+d*h,y,"plum")
      if i>=4 and i<=9 then c:px(x+d*b,y,d<0 and "honey" or "amber") end
    end
    local pin=x+d*(broad and 18 or 12)-1
    c:fill(pin,13,3,3,"pitch")
    c:fill(pin,13,2,2,"bronze")
    c:px(pin,13,d<0 and "honey" or "straw")
  end
  wing(-1,left)
  wing(1,right)
  flutes(x-6,10,16,{"ink","bronze","gold","plum","dusk","amber","copper",
    "bronze","umber","plum","dusk","wine","ink"})
  c:fill(x-4,10,9,2,"plum")
  c:fill(x-3,12,7,1,"dusk")
  c:fill(x-1,19,1,4,"gold")
  c:circle(x,16,3,"wine",true)
  c:circle(x,16,2,"amber",true)
  c:fill(x-1,15,2,2,"honey")
  c:px(x-1,15,"sun")
  if broad then
    for _,dx in ipairs({-10,10}) do
      flutes(x+dx-2,10,14,{"plum","dusk","bronze","umber","ink"})
      c:fill(x+dx-1,10,3,2,"plum")
      c:fill(x+dx-1,13,1,6,"gold")
    end
    cuff(x,23,16)
  else
    cuff(x,23,9)
  end
end

-- Steel guides under the moving load.
local function guides(x)
  for _,dx in ipairs({-22,22}) do
    flutes(x+dx-2,10,94,{"ink","slate","patina","steel","pitch"})
    c:fill(x+dx-1,10,3,6,"navy")
    c:fill(x+dx-1,45,1,17,"patina")
    c:fill(x+dx,75,1,13,"ice")
    for _,y in ipairs({13,54,92}) do
      bands(x+dx-3,y,7,{"ink","dusk","umber","ink"})
      c:px(x+dx-1,y+1,"honey")
    end
  end
  for _,y in ipairs({14,55,93}) do
    bands(x-19,y,39,{"pitch","steel","ink"})
  end
end

-- Wide pump barrel. The return light grows cooler and broader towards the spray.
local function barrel(x)
  flutes(x-13,10,94,{"ink","steel","patina","slate","pitch","plum","dusk",
    "bronze","ink","umber","copper","gold","honey","amber","copper","bronze",
    "wine","plum","ink","alloy","umber","plum","pitch","steel","navy","slate","ink"})
  for _,y in ipairs({22,45,69,87}) do
    c:fill(x-2,y,1,6,"wax")
    c:fill(x-3,y+4,1,7,"honey")
    c:fill(x+1,y+3,1,6,"gold")
    c:fill(x-11,y+2,1,7,"ice")
    c:fill(x+10,y+6,1,6,"slate")
  end
  c:fill(x-8,20,1,13,"copper")
  c:fill(x-7,25,1,7,"straw")
  c:fill(x-4,49,1,16,"copper")
  c:fill(x-7,58,1,14,"straw")
  c:fill(x-12,65,1,5,"patina")
  c:fill(x-10,89,1,8,"patina")
  c:fill(x-7,99,1,5,"straw")
  c:fill(x+7,29,1,6,"dusk")
  c:fill(x+10,29,1,6,"slate")
  c:fill(x+6,64,1,19,"dusk")
  c:fill(x+11,54,1,10,"steel")
  c:fill(x+10,79,1,11,"slate")
  c:fill(x+11,91,1,6,"patina")
end

-- Chamfered upper bearing casting and its recessed, bolted face.
local function capital(x)
  for i,r in ipairs({29,25,22,20,18,17,16,15,14}) do
    local y=i+9
    c:fill(x-r,y,r*2+1,1,"ink")
    c:fill(x-r+2,y,r*2-3,1,i<3 and "pitch" or "steel")
    c:fill(x-r+2,y,2,1,i<4 and "umber" or "dusk")
    c:fill(x+r-3,y,2,1,"navy")
  end
  c:path({{x-19,13},{x-17,13},{x-15,15},{x-13,15}},"dusk")
  c:fill(x-17,13,2,1,"straw")
  c:fill(x+13,14,3,1,"navy")
  for _,u in ipairs({-12,10}) do
    c:fill(x+u,12,3,3,"pitch")
    c:fill(x+u,12,2,2,"bronze")
    c:px(x+u,12,u<0 and "wax" or "straw")
  end
  flutes(x-6,10,10,{"ink","bronze","dusk","plum","bronze","gold","copper",
    "bronze","umber","plum","dusk","wine","ink"})
  c:fill(x-5,10,11,2,"plum")
  c:fill(x-2,13,5,3,"amber")
  metal.rivet(c,x-1,13,brass,true)
  cuff(x,16,16)
end

-- The long plates share a top edge and rolled return with the lift.
-- Broad, oblique reflections travel across the polished faces.
local function plate(x,w,g,n)
  local r=x+w-1
  bands(x,0,1,{"bronze","umber","plum","plum","ink","ink","ink","plum","plum"})
  bands(x+1,0,1,{"sun","wax","honey","gold","gold","copper","bronze"})
  bands(r,0,1,{"gold","copper","bronze","bronze","umber","umber","wine"})
  c:fill(x+2,1,w//2,1,"wax")
  c:fill(x+2,3,w//3,2,"gold")
  c:fill(r-5,4,5,1,"copper")
  c:fill(x+1,0,g+n+1,1,"sun")
  c:fill(x+g+1,2,n+1,1,"honey")
  c:fill(x+g,3,n,1,"wax")
  c:fill(x+g-1,4,n,1,"honey")
  c:fill(x+g,3,n//2,1,"sun")
  c:fill(x+g-1,6,n+2,1,"honey")
  c:fill(x+2,8,g,1,"bronze")
  if w>=40 then
    -- A second, narrower reflection where the long plates turn.
    c:fill(r-11,2,4,1,"gold")
    c:fill(r-12,3,4,1,"honey")
    c:fill(r-13,4,3,1,"gold")
    c:fill(r-15,6,6,1,"straw")
    c:fill(x+5,5,6,1,"amber")
    c:fill(x+6,8,7,1,"dusk")
  end
  metal.rivet(c,x+3,3,brass,true)
  metal.rivet(c,r-3,3,brass,true)
end

ram(32,44,79)
ram(96,36,81)
ram(160,36,81)
guides(224)
barrel(224)
capital(224)
cuff(224,35,15)
cuff(224,72,15)
for _,x in ipairs({304,400,608}) do
  ram(x,36,74)
  knee(x,wide,x==608 and short or wide)
end
barrel(496)
knee(496,long,long)
cuff(496,41,15)
cuff(496,80,15)

bands(0,0,640,{"wax","honey","gold","amber","amber","copper","amber","plum","umber","ink"})
for _,p in ipairs({
  {0,16,7,3},{16,32,9,10},{48,32,15,5},{80,32,13,9},{112,32,8,6},
  {144,32,16,10},{176,16,7,4},{192,16,6,3},{208,32,12,8},{240,48,17,14},
  {288,32,16,5},{320,32,8,6},{352,32,15,9},{384,32,9,10},{416,40,17,8},
  {456,24,9,5},{480,32,12,8},{512,32,14,6},{544,48,11,13},{592,32,16,8},
  {624,16,7,3},
}) do plate(table.unpack(p)) end

-- Only this shaded sill becomes visible when the platform rises six pixels.
bands(0,4,208,{"pitch","navy","steel","plum","umber","ink"})
for _,x in ipairs({1,17,49,81,113,145,177,193}) do
  c:fill(x,5,7,3,"plum")
  c:fill(x,5,6,2,"bronze")
  c:fill(x,5,3,1,"dusk")
  c:fill(x+7,6,6,1,"slate")
end
c:fill(0,0,1,10,"ink")
c:fill(207,0,1,10,"ink")
c:fill(639,0,1,10,"ink")
return s

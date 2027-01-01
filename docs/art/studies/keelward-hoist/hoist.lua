-- Keelward, 640 × 180. The locked cradle of a passenger steamer in winter sun.
-- Visual target: keelward-v1
-- Straight elevation. The side towers, hull and lift feed mount separately.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"ink","#33223b"}, {"wine","#623344"}, {"red","#914338"},
  {"bronze","#b85b37"}, {"copper","#ce6a35"}, {"amber","#e99842"},
  {"gold","#ffba54"}, {"straw","#ffde8a"}, {"sun","#fffcdf"},
  {"slate","#38344b"}, {"steel","#544458"}, {"oak","#785456"},
  {"cut","#ab7054"}, {"lit","#e4a565"}, {"peach","#ffd59c"}
}) do palette[#palette+1] = colour end

local s = px.sprite{w=640, h=180, palette=palette}
local c = s:cel("structures",1)
local mat = require("arcane.materials")
local brass = {"wine","red","copper","amber","straw","sun"}
local lifts = {204,494}
local function rows(x,y,w,colours)
  for n,tone in ipairs(colours) do c:fill(x,y+n-1,w,1,tone) end
end
local function pin(x,y,bright)
  c:fill(x-1,y-1,3,3,"ink")
  c:fill(x-1,y-1,2,2,bright and "gold" or "cut")
  c:px(x-1,y-1,bright and "sun" or "peach")
  c:px(x,y,bright and "copper" or "oak")
end

-- The deep web continues above the camera. The sun catches the inner
-- bevels near the bow, while the ends sit in the shadows of the piers.
local function girder()
  local joints = {18,55,92,129,166,204,240,276,312,349,386,422,458,494,530,566,602,638}
  for _,x in ipairs(joints) do
    for _,dir in ipairs({-1,1}) do
      for i=0,16 do
        local y = 10-(i*4+2)//5
        local u = x+i*dir
        local cast = u>35 and u<139
        c:fill(u,y-2,1,6,cast and "steel" or "slate")
        c:fill(u,y-1,1,3,dir<0 and not cast and "steel" or "oak")
        c:px(u,y-1,cast and "lit" or "cut")
        if i>=6 and i<10 then c:px(u,y,cast and "lit" or "cut") end
      end
    end
    c:fill(x-2,0,5,12,"slate")
    c:fill(x-1,0,3,11,"oak")
    c:fill(x-1,0,1,7,"cut")
  end
  rows(0,9,640,{"steel","cut","oak","steel","slate","pants_d"})
  rows(42,12,105,{"oak","steel","slate"})
  rows(64,12,51,{"cut","oak","steel"})
  for i,x in ipairs(joints) do
    local sunny = x>36 and x<162
    local w = (joints[i+1] or 641)-x
    c:fill(x+3,10,w-3,1,sunny and "lit" or "cut")
    c:fill(x+4,11,w//3,1,sunny and "cut" or "oak")
    c:fill(x+10,9,7+i%4,1,sunny and "peach" or "cut")
    c:fill(x+7,12,4,1,"oak")
    c:fill(x-3,8,7,8,"slate")
    rows(x-2,8,5,{sunny and "straw" or "lit","cut","cut","oak","oak","wine","cut","wine","ink"})
    c:fill(x-2,9,1,5,sunny and "gold" or "lit")
    pin(x,11,sunny)
  end
end

-- Fourteen teeth cast into the rim around an eight-spoke drum.
local function drum(x)
  local y = 10
  local body = {{x-21,-1},{x+21,-1},{x+21,17},{x+17,21},{x+14,21},
                {x+12,24},{x-13,24},{x-17,21},{x-21,17}}
  c:poly(body,"steel"):path(body,"ink",true)
  for _,d in ipairs({-1,1}) do
    local a = x+18*d
    c:fill(a-3,0,7,19,"ink")
    c:fill(a-2,0,5,17,"oak")
    c:fill(a-2,0,1,16,d<0 and "straw" or "lit")
    c:fill(a-1,0,1,16,"cut")
    c:fill(a+2,0,1,18,"wine")
    rows(a-2,12,5,{"lit","cut","oak","wine","steel","ink"})
    pin(a,8,d<0)
    mat.rivet(c,a-1,13,brass,false)
  end
  for i=0,13 do
    local t = i*math.pi/7
    local a,b = x+14*math.cos(t),y+14*math.sin(t)
    c:fill(a-2,b-2,5,5,"ink")
    c:fill(a-1,b-1,3,3,i>7 and "cut" or "wine")
    c:fill(a-1,b-1,2,1,"lit")
  end
  c:circle(x,y,14,"ink",true)
  c:circle(x,y,13,"bronze",true)
  c:circle(x-1,y-1,12,"gold",true)
  c:circle(x,y,11,"red",true)
  c:circle(x,y,10,"ink",true)
  c:circle(x+1,y+1,9,"cut",true)
  c:circle(x+1,y+1,7,"wine",true)
  for i=0,7 do
    local a,b = 10*math.cos(i*math.pi/4),10*math.sin(i*math.pi/4)
    for j=-1,2 do
      local u,v = math.abs(a)<1 and j or 0, math.abs(a)<1 and 0 or j
      local tone = ({"ink","gold","copper","red"})[j+2]
      c:line(x+u,y+v,x+u+a,y+v+b,tone)
    end
  end
  c:path({{x-13,10},{x-13,7},{x-11,3},{x-8,0}},"straw")
  c:line(x-11,3,x-9,1,"sun")
  c:line(x-12,7,x-12,10,"gold")
  c:path({{x-12,13},{x-11,16},{x-8,19},{x-6,20}},"straw")
  c:path({{x+6,21},{x+10,18},{x+12,14}},"amber")
  c:path({{x+9,1},{x+11,4},{x+12,7},{x+12,9}},"gold")
  c:circle(x,y,6,"ink",true)
  c:circle(x,y,5,"copper",true)
  c:circle(x-1,y-1,4,"straw",true)
  c:circle(x,y,3,"amber",true)
  c:circle(x,y,2,"red",true)
  c:line(x-3,7,x-1,6,"sun")
  pin(x,y,true)
end

-- A broad face link followed by a narrow link seen edge-on. The light
-- falls away below the gunwale. Both runs stay centred over their shoes.
local function chain(x)
  local link = {
    "..iiiii..", ".ihggaai.", "ihgiiirri", "isri..igi", "ihc...igi",
    "igc...iai", "igc...ihi", "iari..igi", "iahiiigci", "irgggacri",
    ".irccrri.", "..iiiii.."
  }
  local edge = {
    ".iii.", "ihgri", "isgci", "ihaci", "igaci", "igari",
    "iaari", "ihari", "igcri", "iacri", "ircri", ".iii."
  }
  for j=0,8 do
    local y = 14+14*j
    local ramp = {i="outline",r="red",c="copper",a="amber",g="gold",
                  h="straw",s=j<7 and "sun" or "straw"}
    c:grid(x-4,y,link,ramp)
  end
  for j=0,7 do
    local ramp = {i="outline",r="wine",c="bronze",a="amber",g="gold",
                  h="straw",s=j<6 and "sun" or "straw"}
    c:grid(x-2,21+14*j,edge,ramp)
  end
end

-- Two continuous bearers. The upper one covers the keel slightly.
-- A handful of long reflections break across their raised lips.
local function rail(x,y,w,bottom)
  rows(x,y,w,{"ink",bottom and "gold" or "straw","gold","amber","red","ink"})
  local stop=x+w-1
  c:fill(x,y,1,6,"ink")
  c:fill(x+1,y+1,1,4,"sun")
  c:fill(stop,y,1,6,"ink")
  for _,u in ipairs({153,182,214,257,280,285,317,367,421,454,508}) do
    if u>x and u<stop-12 then
      local n=3+u%8
      c:fill(u,y+1,n,1,bottom and "straw" or "sun")
      c:fill(u-1,y+2,n//2,1,"straw")
      c:fill(u+n+1,y+3,3,1,"copper")
    end
  end
  for u=x+6,stop-3,17 do
    mat.rivet(c,u,y+2,brass,true)
    c:fill(u+3,y+3,2,1,"copper")
  end
end

local function arch(x)
  local rise={0,1,2,3,4,5,5,6,6,7,7,7,8,8,8,8}
  for _,dir in ipairs({-1,1}) do
    for i=0,15 do
      local u,v=x+dir*(15-i),160-rise[i+1]
      local face = dir<0 and "amber" or "copper"
      rows(u,v,1,{"wine",dir<0 and "gold" or "amber",face,"red","ink"})
      if i>=6 and i<=10 and dir<0 then c:px(u,v+1,"straw") end
    end
  end
end

local function cradle()
  -- The cross ties behind the arches stay cool in the shade of the ship.
  for x=179,479,30 do
    for i=0,13 do
      rows(x-7+i,151+(i*3)//4,1,{"slate","oak","steel","ink"})
    end
  end
  rows(164,154,357,{"slate","pants_d"})
  for x=209,479,30 do arch(x) end
  -- Outboard cheeks step up into the ends of the top rail.
  for _,dir in ipairs({-1,1}) do
    for i=0,18 do
      local x = dir<0 and 153+i or 528-i
      local y = 150+i*2//3
      rows(x,y,1,{"wine","straw","amber","copper","red","ink"})
    end
  end
  rows(176,164,335,{"wine","steel","slate","ink"})
  rail(170,160,343,true)
  rail(150,148,383,false)

  -- Four keepers, the two inner ones pinned through both beams.
  for _,x in ipairs({225,284,404,463}) do
    if x==284 or x==404 then
      c:fill(x-3,149,7,16,"ink")
      c:fill(x-2,149,5,15,"red")
      c:fill(x-2,149,3,14,"amber")
      c:fill(x-2,149,1,14,"straw")
      rows(x-3,149,7,{"straw","gold","amber","bronze","wine"})
      pin(x,151,true)
    end
    c:fill(x-5,160,11,8,"ink")
    c:fill(x-4,164,9,6,"ink")
    rows(x-4,160,9,{"sun","gold","amber","amber","bronze","wine"})
    c:fill(x-4,161,1,5,"straw")
    c:fill(x+4,161,1,5,"red")
    rows(x-3,166,7,{"cut","oak","wine"})
    mat.rivet(c,x-1,161,brass,true)
  end

  -- A short 15-pixel flange accepts the glass lift line on the right.
  rows(523,148,10,{"ink","sun","straw","amber","copper","red","wine",
                   "steel","ink","oak","red","copper","bronze","wine","ink"})
  c:fill(523,148,1,15,"ink")
  c:fill(524,149,1,11,"straw")
  c:fill(525,150,3,10,"amber")
  c:fill(528,148,1,15,"wine")
  c:fill(531,149,1,3,"straw")
  c:fill(532,148,1,15,"ink")
  pin(526,152,true)
  pin(526,158,false)
end

-- Load blocks. A pair of dark jaws locks each rail between the flanking
-- bolts. The broad strap in front rolls away under the bottom of the keel.
local function shoe(x)
  c:fill(x-13,143,27,25,"outline")
  c:fill(x-10,137,21,36,"outline")
  c:fill(x-9,138,19,34,"steel")
  for _,dir in ipairs({-1,1}) do
    local u=x+12*dir
    local v=x+9*dir
    c:fill(v-1,137,3,33,"wine")
    c:fill(v,138,1,29,dir<0 and "cut" or "oak")
    rows(v-1,137,3,{"straw","gold","amber","copper","red","wine"})
    c:fill(v-1,143,1,12,"lit")
    rows(v,166,1,{"amber","cut","oak","wine","cut","red"})
    c:fill(u-2,143,5,26,"ink")
    c:fill(u-1,144,3,24,"red")
    c:fill(u-1,144,2,20,dir<0 and "amber" or "copper")
    c:fill(u-1,144,1,17,dir<0 and "straw" or "gold")
    c:fill(u-1,149,3,3,"amber")
    rows(u-1,144,3,{"sun","gold","amber"})
    rows(u-1,161,3,{"gold","amber","copper","red","wine","oak"})
    pin(u,151,true)
    pin(u,163,true)
  end

  -- Two raised rims and a broad face with the sky caught on the roll.
  c:fill(x-7,132,15,44,"outline")
  c:fill(x-6,144,13,33,"outline")
  c:fill(x-6,135,13,39,"red")
  c:fill(x-5,135,11,40,"bronze")
  rows(x-5,135,11,{"red","copper","amber","amber","gold","gold",
                    "straw","sun","straw","gold","amber","amber","copper"})
  c:fill(x-4,148,5,12,"copper")
  c:fill(x-3,148,6,2,"amber")
  c:fill(x-2,150,4,1,"amber")
  c:fill(x-4,147,1,12,"amber")
  c:fill(x-4,148,1,4,"gold")
  c:fill(x+3,148,2,12,"red")
  c:fill(x+2,155,2,5,"bronze")
  rows(x-5,160,11,{"red","wine","straw","gold","amber","copper","red",
                    "copper","bronze","bronze","red","red","wine","oak","wine"})
  c:fill(x-4,167,4,2,"amber")
  c:fill(x-4,169,3,2,"copper")
  c:fill(x+2,167,2,4,"red")
  c:fill(x+3,170,2,2,"wine")
  c:fill(x-4,173,6,1,"cut")
  c:fill(x-6,135,1,30,"amber")
  c:fill(x-5,146,1,15,"wine")
  c:fill(x-5,137,1,8,"sun")
  c:fill(x-4,141,3,4,"straw")
  c:fill(x-4,141,4,2,"sun")
  c:fill(x+2,143,2,1,"gold")
  c:fill(x-5,165,1,7,"cut")
  c:fill(x+5,136,1,33,"wine")
  c:fill(x+6,137,1,8,"gold")
  c:fill(x+6,145,1,20,"copper")
  c:fill(x+6,165,1,7,"oak")
  c:fill(x-2,145,5,1,"straw")
  c:fill(x-6,141,1,7,"straw")
  c:fill(x-6,161,1,6,"gold")
  c:fill(x-6,167,1,6,"bronze")
  c:fill(x-5,162,4,1,"sun")
  pin(x,137,true)
  for _,u in ipairs({x-3,x+2}) do
    mat.rivet(c,u,147,brass,true)
    mat.rivet(c,u,158,brass,false)
  end

  -- The lowest link goes through this cap.
  c:fill(x-6,128,13,2,"ink")
  c:fill(x-5,129,11,1,"gold")
  c:fill(x-8,130,17,6,"ink")
  rows(x-7,131,15,{"straw","gold","amber","red"})
  c:fill(x-7,131,6,1,"sun")
  c:fill(x-6,132,1,2,"straw")
  c:fill(x+6,132,1,2,"copper")
  mat.rivet(c,x-4,132,brass,true)
  mat.rivet(c,x+3,132,brass,true)
end

-- The five leaves on the ship's bow recur on the centre escutcheon.
local function crest(x)
  local shield = {{x-18,148},{x+18,148},{x+20,150},{x+20,156},{x+17,159},
                  {x+11,161},{x+6,165},{x+2,171},{x-2,171},{x-6,165},
                  {x-11,161},{x-17,159},{x-20,156},{x-20,150}}
  c:poly(shield,"copper"):path(shield,"ink",true)
  local inset = {{x-15,151},{x+15,151},{x+17,153},{x+16,156},{x+10,158},
                 {x+5,162},{x,168},{x-5,162},{x-10,158},{x-16,156},
                 {x-17,153}}
  c:poly(inset,"slate"):path(inset,"wine",true)
  c:fill(x-17,149,35,1,"straw")
  c:fill(x-16,150,33,1,"gold")
  c:fill(x-15,149,8,1,"sun")
  c:fill(x-2,149,4,1,"sun")
  for _,dir in ipairs({-1,1}) do
    local function path(tone,points)
      local line={}
      for n,p in ipairs(points) do line[n]={x+dir*p[1],p[2]} end
      c:path(line,tone)
    end
    path("amber",{{18,150},{19,152},{19,156},{16,158},{10,160},{3,166}})
    path(dir<0 and "sun" or "straw",{{17,150},{18,151},{18,155},{16,157}})
    path("gold",{{15,158},{10,159},{6,162}})
    pin(x+dir*16,152,true)
    path("copper",{{1,166},{5,161},{10,157},{13,157}})
    path("gold",{{1,165},{4,161},{10,156},{13,156}})
    path("straw",{{7,157},{10,155},{11,155}})
    path("amber",{{1,163},{5,155},{7,154}})
    path("gold",{{1,162},{4,155},{6,153}})
    path("straw",{{4,155},{5,153},{6,153}})
  end
  c:poly({{x-2,155},{x,152},{x+2,155},{x,164}},"gold")
  c:line(x,153,x,159,"straw")
  c:line(x-1,155,x,153,"sun")
  c:line(x,160,x,167,"amber")
  c:circle(x,167,3,"ink",true)
  c:circle(x,167,2,"amber",true)
  pin(x,167,true)
end

girder()
cradle()
crest(344)
for _,x in ipairs(lifts) do
  drum(x)
  chain(x)
  shoe(x)
end

return s

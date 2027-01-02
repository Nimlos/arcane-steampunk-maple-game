-- Veyra. The fruit exchange, a 266 × 216 side elevation above the lift street.
-- Visual target: veyra-v3
-- The awnings step down to the east. A saffron stall opens onto the falls.
local palette = {table.unpack((require("palette")))}
local function ramp(name, codes)
  local shades = {}
  for hex in codes:gmatch("%x+") do
    local tone = name .. (#shades+1)
    palette[#palette+1] = {tone, "#"..hex}
    shades[#shades+1] = tone
  end
  return shades
end

local stone = ramp("marble", [[
  352d4d 413d65 545682 676b99 8587b2 a6a5c7 c5bfd4 d8cbd7
  e6d3ce ffe0c6 fff0cd fffbe1
]])
local gold = ramp("gilt", "48243c 773737 a14d2c d67c27 f4a530 ffd350 fff19b fffff1")
local blue = ramp("indigo", "202344 213166 24498d 1865ad 2688cf 3cb0de 85e3f2 ccf9fa")
local rose = ramp("silk", "581f48 8d214b bb2751 e22a57 ff516c ff8a86 ffc69e ffe7be")
local yellow = ramp("saffron", "80343b b34b1a e57d0a ffa907 ffd018 ffea45 fff694 ffffe7")
local teal = ramp("lagoon", "143450 145562 006f7f 028e93 12b7ad 4bdcca aef6cf ffffee")
local wood = ramp("timber", "432f48 643c4c 804645 9c5a40 b76e40 dd934e ffb865 ffdb8d")
local hall = ramp("hall", "34304a 403a57 484465 555175 686185 826f8c 977b88 bc9792")
local fire = ramp("flame", "9a3e26 db5212 ff9110 ffcd23 fff68b fffff5")
local green = ramp("sprig", "1c2a48 174d55 177a51 579f2e a8d31d ddee20 fff954 fffda5")
local bloom = ramp("flower", "402657 763579 af4ea8 e76dc9 ffb1e0 ffe6f3 fffdf3")
local apple = ramp("pippin", "721b38 a21c26 cd1e22 f12e23 ff5440 ff866b ffb68c fffde1")
local amber = ramp("lit", "462940 5b3143 7f3a38 aa5135 d57540 f79b45 ffbf60 ffdd89")
local s = px.sprite{w=266, h=216, palette=palette}
local c = s:layer("structures")
local curves = require("arcane.curves")
local ink = stone[1]
local floor, abs, sqrt, min, max = math.floor, math.abs, math.sqrt, math.min, math.max
local function round(n) return floor(n+.5) end
local function shade(r,t) return r[min(#r,max(1,round(t)))] end
local function rows(x,y,w,...)
  for i,t in ipairs({...}) do c:fill(x,y+i-1,w,1,t) end
end
local function cols(x,y,h,...)
  for i,t in ipairs({...}) do c:fill(x+i-1,y,1,h,t) end
end

-- Irregular courses of sun-warmed stone, kept cool in the shade of the cornice.
local function wall(x,y,w,h)
  c:fill(x,y,w,h,stone[3])
  c:rect(x,y,w,h,ink)
  for j=0,(h-1)//7 do
    local a = x+1
    local b = y+1+j*7
    local height = min(6,y+h-b-1)
    while a<x+w-1 do
      local span = min((a==x+1 and j%2==1) and 7 or 13+(a+5*j)%5,x+w-a-1)
      local t = 8+(a+j)%2
      if j==0 then t=5 end
      if a>x+w*.75 then t=t-1 end
      if height>=1 then
        c:fill(a,b,span,height,stone[t])
        c:fill(a,b,span,1,stone[t+1])
        c:fill(a,b,1,height,stone[t+1])
        c:fill(a+span-1,b,1,height,stone[t-2])
        if span>6 and height>3 then
          c:fill(a+1,b+1,3+(j%3),1,stone[t+1])
          c:fill(a+span-5,b+height-1,4,1,stone[t-1])
          c:px(a+span-2,b+height-2,stone[t-1])
        end
      end
      a = a+span+1
    end
  end
end

local function cornice(x,y,w)
  wall(x+2,y+2,w-4,9)
  rows(x,y,w,ink,stone[10],stone[8],stone[4])
  for a=x+1,x+w-2,20 do
    c:fill(a,y+1,1,3,stone[5])
    c:fill(a+1,y+1,min(11,x+w-2-a),1,stone[11])
    c:fill(a+1,y+2,min(6,x+w-2-a),1,stone[9])
  end
  rows(x+1,y+9,w-2,stone[4],stone[7],stone[2])
  cols(x,y,4,ink)
  cols(x+w-1,y,4,ink)
end

-- Each curved moulding encloses a second, deeper opening. A band of
-- reflected sky falls across the glazed shutters behind the counter.
local function arch(x,y,r,base)
  for a=-r,r do
    for b=-r,base-y do
      local d = sqrt(a*a+min(0,b)^2)
      if d<=r+.4 then
        local face
        if d>=r-5 then
          local j = b<0 and math.atan(a,-b)*13/math.pi or (b+4)*.11
          local seam = abs(j-round(j))
          local key = abs(j)<.5 and b<0
          local t = 9-(a>r/2 and 1 or 0)
          if d>r-.6 or d<r-4.1 then t=2
          elseif seam>.418 then t=4
          elseif d>=r-1.6 then t=t+2
          elseif d<r-3.1 then t=t-2
          elseif seam>.3 then t=t-1 end
          face = key and shade(gold,t-4) or shade(stone,t)
        elseif d>=r-6 then face=gold[a<0 and 5 or 3]
        elseif d>=r-7 then face=hall[1]
        elseif d>=r-10 then face=hall[a>0 and 4 or 2]
        else
          local deep = sqrt(a*a+min(0,b-5)^2)
          local t = deep>r-12 and 1 or 3
          if t==3 and abs(a)<r-13 then
            if (a+2)%8==0 or b%14==10 then t=2
            elseif b>0 then
              t=4+((a+b)//6)%2
              if a<0 and (a+b)%11<4 then t=t+1 end
            end
          end
          face=hall[t]
        end
        c:px(x+a,y+b,face)
      end
    end
  end
  for _,u in ipairs({x-r,x+r-5}) do
    rows(u-1,y-1,8,stone[2],stone[10],stone[7],stone[3])
    rows(u-1,base-4,8,stone[2],stone[9],stone[5],stone[6],stone[2])
  end
end

local function cupola()
  local centre = 66
  local h = 36
  local r = 51
  for y=12,48 do
    local w = r*sqrt(1-((48-y)/(h+.2))^2)
    for x=round(centre-w),round(centre+w) do
      local a = (x-centre)/w
      local rib = a-round(a/.4)*.4
      local v = (y-12)/6
      local tile = a*7+floor(v)%2*.5
      local join = v%1+(tile-round(tile))^2
      local t = 5.3-2.4*(a+.5)^2-.08*(y-19)
      if join>1 or abs(tile-round(tile))>.44 then t=t-1 end
      if abs(a+.46)<.16 and y<=29 then t=t+1.6 end
      if y>=42 then t=t-1 end
      local colour = shade(blue,t)
      if abs(x-centre)>=w-.9 then colour=ink
      elseif abs(x-centre)>=w-2 then colour=gold[x<centre and 7 or 4]
      elseif abs(rib*w)<=2 then
        local n = floor(rib*w)+2
        colour = gold[({1,7,5,3,1})[n+1]]
        if a>.1 and n==1 then colour=gold[6] end
      elseif rib*w<3 and rib>0 then colour=shade(blue,t-1.6) end
      c:px(x,y,colour)
    end
  end
  for x=centre-r,centre+r do
    local y = round(48-h*sqrt(1-((x-centre)/r)^2))
    c:px(x,y-1,ink)
    c:px(x,y,gold[x<centre and 7 or 5])
  end
  c:grid(centre-5,1,{
    ".....i.....",
    "....iyi....",
    "...iWgbi...",
    "...iygbi...",
    "....ibi....",
    "....iyi....",
    "....igb....",
    "...iWgbi...",
    "..iWyggbi..",
    "..iygaabi..",
    ".iygaaaabi.",
    "ibbbbbbbbbi",
  },{i=ink,b=gold[2],a=gold[4],g=gold[5],y=gold[6],W=gold[8]})
  rows(11,44,111,ink,gold[6],gold[4],gold[2])
  for _,x in ipairs({16,26,46,66,86,106,116}) do
    rows(x-3,42,7,ink,gold[6],gold[4],gold[3],gold[3],ink)
    cols(x-3,43,4,ink,gold[5])
    cols(x+2,43,4,gold[2],ink)
    c:px(x-1,43,gold[8])
    c:px(x,45,gold[6])
  end
  rows(6,48,121,ink,stone[11],stone[9],stone[6],stone[3],ink)
  for x=8,125,17 do
    cols(x,49,4,stone[5],stone[8])
    c:fill(x+2,49,8,1,stone[12])
  end
end

local function masonry()
  wall(5,145,214,71)
  for _,x in ipairs({32,85,138,191}) do arch(x,175,25,215) end
  wall(7,103,182,37)
  for _,x in ipairs({25,61,97,133,169}) do arch(x,123,17,139) end
  wall(8,50,117,51)
  for _,x in ipairs({28,66,100}) do arch(x,72,18,99) end
  cupola()
  cornice(5,99,188)
  cornice(2,139,220)
end

-- Spun brass and amber glass. Reflections on the reveals stop at the
-- stone arris. A small chain runs all the way up to the crossbar.
local function lantern(x,y,chain)
  for v=-7,7 do
    for u=-8,8 do
      local dist = u*u+v*v
      local col = c:get(x+u,y+v)
      if dist<68 and col then
        local n = col:match("^hall(%d+)$")
        if n then
          c:px(x+u,y+v,shade(amber,n+(dist<29 and 2 or dist<49 and 1 or 0)))
        elseif dist<40 then
          n = col:match("^marble(%d+)$")
          if n then c:px(x+u,y+v,shade(wood,n-1)) end
        end
      end
    end
  end
  c:fill(x,chain,1,y-chain,wood[1])
  for n=chain,y-6,3 do c:fill(x-1,n,1,2,gold[4]) end
  c:grid(x-4,y-6,{
    "....i....",
    "...igi...",
    "..igabi..",
    ".iYgaabi.",
    "ibbbbbbbI",
    ".agaogaa.",
    ".bpyWypb.",
    ".byWWWob.",
    ".bpWWygb.",
    ".boorrob.",
    ".iYgaabi.",
    "..ibabi..",
    "....b....",
  },{i=wood[1],I=gold[1],b=gold[2],a=gold[4],g=gold[5],Y=gold[7],
     r=fire[2],o=fire[3],p=fire[4],y=fire[5],W=fire[6]})
end

local function banner(x,y)
  c:poly({{x-8,y},{x+8,y},{x+8,y+25},{x,y+32},{x-8,y+25}},ink)
  for k=-7,7 do
    local h = 30-abs(k)
    local t = 3-math.cos((k+4)*.66)
    c:fill(x+k,y+1,1,h,shade(blue,t))
    c:fill(x+k,y+h-1,1,2,gold[k<3 and 6 or 5])
  end
  cols(x-7,y+1,23,gold[6],blue[3])
  cols(x+6,y+1,23,blue[2],gold[4])
  c:grid(x-5,y+7,{
    ".....y.....",
    "....ygg....",
    "....ygb....",
    ".....g.....",
    "y...ygb...g",
    "yygyygggggb",
    ".bgyWgggbb.",
    "...bygab...",
    "...g.g.g...",
    "..g..g..b..",
    ".....g.....",
    "....yga....",
    ".....b.....",
  },{y=gold[6],g=gold[5],a=gold[4],b=gold[3],W=gold[7]})
  rows(x-11,y,23,ink,gold[6],gold[3],ink)
  for _,u in ipairs({x-10,x+10}) do
    c:circle(u,y+1,2,gold[1],true)
    c:circle(u,y+1,1,gold[5],true)
    c:px(u-1,y,gold[7])
  end
end

local function upright(x,y,base)
  cols(x-2,y,base-y,wood[1],wood[6],wood[4],wood[2],wood[1])
  rows(x-3,base-6,7,wood[1],gold[6],gold[4],wood[1],wood[3],wood[2])
  rows(x-3,y+6,7,wood[1],gold[5],gold[3],wood[1])
end

-- Stitched panels fall from a single finial. Most of the light catches
-- the ridges on the left. Each short scallop folds over its own shadow.
local function silk(x,y,n,rise,cloth,base)
  local w = n*9
  local tip = x+floor(w*.46)
  local eave = y+rise
  for _,a in ipairs({x+4,x+w-4}) do
    upright(a,eave,base)
    local sign = a==x+4 and 1 or -1
    for j=0,2 do
      c:line(a+sign,eave+15+j,a+12*sign,eave+4+j,({wood[1],gold[4],wood[1]})[j+1])
    end
  end
  for j=0,rise do
    local u = j/rise
    local weight = u^.82
    local left = round(tip-(tip-x)*weight)
    local right = round(tip+(x+w-tip)*weight)
    for a=left,right do
      local f = (a-left)/max(1,right-left)
      local phase = (f*n)%1
      local t = 5.4-f*1.6-.7*u+math.sin(phase*math.pi)*.85
      if phase<.25 then t=t+1 end
      if phase>.8 then t=t-1.6 end
      if phase<.14 and j>2 then t=t+1.5 end
      local tone = shade(cloth,t)
      if j==rise then tone=gold[2]
      elseif j==rise-1 then tone=shade(cloth,6-f)
      elseif a==left then tone=gold[7]
      elseif a==right then tone=gold[4] end
      c:px(a,y+j,tone)
    end
  end
  -- Interrupted gold seams and the narrow bright cord at the lower fold.
  for i=0,n do
    local a = x+9*i
    local b = round(tip+(a-tip)*.5)
    c:line(tip,y,b,y+floor(rise*.43),shade(cloth,7.5-i/n))
    c:line(b,y+floor(rise*.43),a,eave-1,gold[i<n*.55 and 7 or 6])
  end
  rows(x,eave,w+1,gold[7],gold[4])
  for i=0,n-1 do
    local a = x+9*i
    for j=0,8 do
      local h = ({3,4,5,6,6,6,6,5,4})[j+1]
      local t = ({2,3,5,5,4,4,4,3,2})[j+1]
      if i>=n-2 then t=t-1 end
      c:fill(a+j,eave+2,1,h,shade(cloth,t))
      c:px(a+j,eave+2,shade(cloth,t+1))
      c:px(a+j,eave+h,shade(cloth,t-1))
      c:px(a+j,eave+h+1,gold[j<4 and 6 or 5])
      c:px(a+j,eave+h+2,gold[2])
    end
    if i%2==0 then
      c:fill(a,eave+2,1,6,gold[4])
      c:px(a,eave+5,gold[7])
    end
  end
  cols(x+w,eave+1,6,wood[2])
  c:circle(tip,y-2,2,gold[1],true)
  c:circle(tip,y-2,1,gold[5],true)
  c:px(tip-1,y-3,gold[8])
  c:fill(tip-1,y,3,1,gold[6])
end

local function lights()
  for _,x in ipairs({28,66,100}) do lantern(x,71,55) end
  for _,x in ipairs({25,61,138}) do lantern(x,120,111) end
  lantern(32,173,156)
  lantern(85,165,155)
  lantern(141,176,156)
  banner(47,51)
  banner(115,51)
  banner(100,107)
  banner(59,154)
  lantern(145,81,72)
  lantern(202,125,115)
  lantern(233,180,167)
  silk(118,62,8,9,rose,99)
  silk(169,108,6,7,rose,139)
  silk(107,103,8,7,yellow,139)
  silk(228,164,4,7,yellow,216)
  silk(184,152,7,11,yellow,216)
  silk(115,151,8,10,teal,216)
end

-- Six courses in the shade of the arcade. The near balustrade drops
-- to the right, with a second flight continuing in behind the fruit.
local function stairs()
  rows(83,189,106,stone[4],stone[5],stone[6])
  for j=0,5 do
    local x = 81+j*5
    local y = 192+j*4
    local w = 192-x
    rows(x,y,w,stone[9],stone[7],stone[6],stone[5])
    for u=x+5,189,21 do
      local span = min(189-u,11+(u*5)%9)
      c:fill(u,y+1,1,2,stone[4])
      c:fill(u+1,y,span,1,stone[10])
      c:fill(u+2,y+1,span//2,1,stone[8])
      c:fill(u+2,y+2,span//4,1,stone[6])
      c:fill(u-5,y+2,4,1,stone[4])
    end
    rows(x,y,27,stone[5],stone[4],stone[3],stone[2])
    c:fill(x+25,y,6,1,stone[7])
    c:fill(x+23,y+1,9,1,stone[5])
  end
  -- Stringer under the brass rail.
  c:poly({{62,177},{89,177},{130,206},{130,215},{62,215}},stone[2])
  c:poly({{65,188},{88,188},{126,215},{65,215}},stone[5])
  for j=0,3 do
    c:fill(67,192+j*7,24+8*j,1,stone[3])
    c:fill(67,193+j*7,24+8*j,1,stone[6])
  end
  for i,t in ipairs({ink,gold[7],gold[5],gold[3],wood[1],
      stone[8],stone[7],stone[5],stone[4],stone[2]}) do
    c:line(88,176+i,129,205+i,t)
    c:fill(61,176+i,27,1,t)
  end
  for _,p in ipairs({{87,177},{128,205}}) do
    local x,y=table.unpack(p)
    cols(x-4,y,216-y,ink,stone[9],stone[8],stone[8],stone[7],stone[6],stone[4],ink)
    rows(x-5,y-2,10,ink,stone[11],stone[9],stone[5],ink)
    rows(x-4,y+3,8,gold[6],gold[4],gold[2])
    c:circle(x-1,y-4,2,gold[2],true)
    c:circle(x-1,y-4,1,gold[5],true)
    c:px(x-2,y-5,gold[7])
  end
end

local function fruit(x,y,colour)
  c:grid(x-2,y-2,{
    ".bbi.",
    "bhMmb",
    "bMMmd",
    "bmmdb",
    ".bdb.",
  },{i=wood[1],b=colour[1],d=colour[2],m=colour[4],M=colour[5],h=colour[8]})
end

local function mound(x,y,colour,other)
  fruit(x-3,y-4,colour)
  fruit(x+2,y-4,other)
  fruit(x+6,y-2,other)
  fruit(x-7,y,colour)
  fruit(x-2,y,colour)
  fruit(x+3,y,other)
  fruit(x+7,y+1,other)
  c:grid(x-5,y-9,{
    "aa....ab",
    ".ba..bb.",
    "..cbbc..",
    "...d....",
  },{a=green[6],b=green[4],c=green[3],d=wood[2]})
end

local function crate(x,y,w,h)
  c:fill(x,y,w,h,wood[1])
  for j=3,h-4,4 do
    rows(x+2,y+j,w-4,wood[3],wood[5],wood[6],wood[2])
    c:fill(x+3,y+j+1,w//3,1,wood[6])
    c:fill(x+w-9,y+j+2,7,1,wood[4])
  end
  for _,a in ipairs({x+1,x+w-5}) do
    cols(a,y+2,h-4,wood[1],wood[7],wood[5],wood[2])
  end
  for _,v in ipairs({y,y+h-4}) do
    rows(x,v,w,wood[1],wood[7],wood[5],wood[1])
    c:fill(x+1,v+1,w//3,1,wood[8])
    for _,a in ipairs({x+1,x+w-5}) do
      cols(a,v+1,2,wood[3],gold[5],gold[4],wood[2])
      c:px(a+1,v+1,gold[7])
    end
  end
end

local function basket(x,y)
  if x==20 or x==197 then
    for i,t in ipairs({wood[1],wood[7],wood[4]}) do
      local r = 11-i
      local handle = curves.cubic({x-r,y},{x-r,y-20},{x+r,y-20},{x+r,y},30)
      c:path(handle,t)
    end
  end
  for dy=0,11 do
    local w = 10-dy//4
    for j=-w,w do
      local u = j/w
      local t = 5.2-((u+.3)^2)*2.1
      if dy%2==1 then t=t-1 end
      if (j+(dy//2)*2)%4==0 then t=t+.8 end
      c:px(x+j,y+dy,abs(j)==w and wood[1] or shade(wood,t))
    end
  end
  rows(x-11,y,23,wood[1],wood[7],wood[5],wood[2])
  c:fill(x-9,y+1,8,1,wood[8])
  for j=-7,6,4 do
    c:fill(x+j,y+4,1,6,wood[3])
    c:fill(x+j,y+5,1,1,wood[5])
    c:fill(x+j,y+8,1,1,wood[5])
    c:px(x+j-1,y+4,wood[7])
  end
  rows(x-8,y+10,17,wood[3],wood[1])
end

local function counters()
  rows(214,211,45,wood[3],wood[2],wood[2],wood[1],wood[1])
  crate(9,191,27,16)
  mound(22,189,yellow,green)
  crate(31,192,26,16)
  mound(44,190,apple,apple)
  crate(54,199,28,16)
  mound(66,196,yellow,yellow)
  crate(179,193,26,16)
  mound(191,191,green,yellow)
  crate(201,190,30,20)
  mound(211,188,apple,apple)
  mound(221,188,apple,yellow)

  mound(197,202,yellow,yellow)
  basket(197,204)
  crate(222,198,26,16)
  mound(236,196,apple,apple)
  for _,p in ipairs({
    {20,204,apple,yellow},{42,204,green,green},{80,204,apple,apple},
    {180,204,apple,yellow},{217,204,green,green},{251,204,yellow,apple}
  }) do
    local x,y,first,second=table.unpack(p)
    mound(x,y-2,first,second)
    basket(x,y)
  end
end

-- Spilled amber light on the shutters and little piles of stock inside
-- each booth break the outline of the distant bridge behind the buyers.
local function booth(x,y,w,h)
  c:fill(x,y,w,h,hall[2])
  for a=x+2,x+w-5,6 do
    cols(a,y+3,h-3,hall[3],hall[4],hall[4],hall[3],hall[2],hall[1])
  end
  rows(x,y+3,w,wood[1],wood[2],hall[1])
  rows(x,y+h-7,w,wood[1],wood[5],wood[3],wood[2],wood[2],wood[1],wood[1])
  for a=x+2,x+w-7,10 do
    c:fill(a,y+h-9,7,2,wood[4])
    c:fill(a+2,y+h-10,3,2,gold[4])
    c:fill(a+1,y+h-10,2,1,gold[6])
    c:fill(a+6,y+h-10,2,2,rose[4])
  end
end

-- Tiny figures read in clusters behind the rails. Hats, aprons, baskets
-- and pointing hands vary along the two galleries.
local function buyer(x,y,dir,coat,pose)
  local function at(a,b,w,h,t)
    c:fill(x+(dir<0 and 1-a-w or a),y+b,w,h,t)
  end
  local fair = pose==1 or pose==3
  local hair = fair and wood[5] or hall[2]
  local top = (pose==2 or pose==4) and stone or coat
  local t = top==stone and 8 or 4
  -- Boots and an asymmetric coat.
  at(-2,-6,2,6,hall[1])
  at(1,-5,2,5,hall[2])
  at(1,-1,3,1,hall[1])
  at(-3,-8,6,5,coat[1])
  at(-2,-9,4,5,coat[3])
  if pose==1 or pose==2 then
    at(-4,-5,8,3,coat[1])
    at(-3,-5,6,2,coat[3])
    at(-1,-7,3,4,coat[4])
    at(1,-6,1,3,coat[5])
  end
  at(-3,-13,6,5,hall[2])
  at(-2,-13,4,4,top[t])
  at(0,-13,2,3,top[t+1])
  at(-2,-9,4,1,wood[3])
  at(1,-9,1,1,gold[5])
  -- Cap, lit cheek, nose and collar.
  at(-2,-17,4,4,hall[1])
  at(-2,-18,3,3,hair)
  at(-1,-17,3,3,wood[6])
  at(0,-17,2,3,wood[8])
  at(1,-16,1,1,hall[1])
  at(2,-15,1,1,wood[7])
  at(-2,-17,2,2,hair)
  at(-2,-14,3,1,stone[10])
  if pose==2 then
    at(-3,-17,2,4,wood[3])
    at(-2,-18,3,2,wood[3])
    at(-1,-18,2,1,wood[6])
  elseif pose==3 then
    at(-3,-18,5,2,coat[2])
    at(-3,-18,5,1,coat[5])
    at(1,-17,3,1,coat[4])
  elseif pose==4 then
    at(-3,-18,4,2,stone[8])
    at(-2,-19,3,1,stone[10])
    at(1,-17,2,1,stone[9])
  else
    at(-3,-17,3,2,hair)
    at(-2,-18,3,1,wood[7])
  end
  at(-3,-12,2,4,top[t-1])
  at(2,-12,2,3,top[t-2])
  if pose==1 then
    at(1,-10,5,2,wood[2])
    at(2,-11,4,2,wood[6])
    at(3,-12,2,1,yellow[6])
    at(5,-12,1,1,rose[5])
  elseif pose==3 then
    at(-5,-13,3,5,wood[3])
    at(-5,-13,3,1,wood[6])
    at(-5,-13,1,5,wood[5])
    at(3,-12,2,2,top[t+1])
    at(5,-13,1,2,wood[8])
  elseif pose==4 then
    at(2,-11,4,1,stone[9])
    at(5,-12,2,1,wood[7])
  else
    at(2,-10,2,2,wood[7])
  end
end

local function rail(x,y,w)
  for a=x+2,x+w-2,10 do
    cols(a,y-8,8,wood[1],gold[4],wood[2])
    c:fill(a+1,y-6,1,3,gold[6])
    if (a-x-2)%30==0 then
      rows(a-1,y-2,5,gold[4],wood[1])
      c:fill(a,y-12,3,4,wood[1])
      c:fill(a+1,y-12,1,3,gold[5])
      c:px(a+1,y-12,gold[7])
    end
  end
  rows(x,y-9,w,wood[1],gold[5],wood[2])
  for a=x+3,x+w-7,17 do
    c:fill(a,y-8,6,1,gold[6])
    c:px(a,y-8,gold[7])
  end
end

local function galleries()
  for _,p in ipairs({
    {20,99,1,teal,3},{32,98,-1,blue,4},{41,98,-1,rose,2},
    {60,99,1,rose,1},{72,99,-1,teal,4},
    {96,98,-1,blue,2},{112,99,1,rose,3},
    {130,99,1,teal,4},{139,99,-1,blue,1},{157,99,1,rose,2},
    {165,98,1,blue,3},{176,99,-1,teal,2},
    {15,139,1,blue,1},{32,139,-1,teal,4},
    {50,139,1,rose,3},{68,138,-1,blue,2},
    {79,138,1,teal,2},{91,139,-1,blue,3},
    {117,139,1,blue,4},{130,138,-1,rose,1},
    {150,139,1,rose,2},{161,139,-1,blue,3},
    {175,139,1,teal,3},{190,138,1,rose,2},{212,139,-1,blue,4},
  }) do buyer(table.unpack(p)) end
  rail(8,99,182)
  rail(6,139,211)
  -- The lowest hatch sits a few steps above the road. Its wares
  -- overlap the aprons of the people working the counter.
  buyer(126,190,1,rose,2)
  buyer(152,190,-1,teal,4)
  buyer(168,190,-1,blue,3)
  buyer(200,191,1,teal,4)
  buyer(250,201,-1,blue,2)
  for _,x in ipairs({122,162}) do
    rows(x,183,16,wood[1],wood[7],wood[4],wood[3],wood[4],wood[2],wood[1])
    for j=0,3 do
      local tone = j==1 and yellow or apple
      c:fill(x+2+j*3,181-j%2,3,2,tone[3])
      c:px(x+2+j*3,181-j%2,tone[7])
    end
  end
end

-- Planted ledges spill in loose arcs. Clusters of pink blossom turn
-- violet where they drop into the shade of the stone courses.
local function leaf(x,y,d,b)
  c:line(x,y+1,x+3*d,y+3,shade(green,b-3))
  c:line(x,y,x+3*d,y+2,green[b-1])
  c:line(x,y,x+3*d,y+1,green[b])
  c:line(x,y,x+d,y,green[b+1])
end

local function petals(x,y,b)
  c:grid(x-2,y-2,{
    ".tt.p.",
    "tpwpps",
    "ppllds",
    ".pdds.",
    "..ss..",
  },{w=bloom[b+2],t=bloom[b+1],p=bloom[b],l=bloom[b-1],d=bloom[2],s=bloom[1]})
end

local function vine(x,y,dx,drop,pink)
  local path = curves.cubic({x,y},{x+dx-2,y+2},{x+dx+2,y+drop-6},{x+dx,y+drop},drop)
  c:path(path,green[1])
  for j=1,drop-1,3 do
    local u,v = table.unpack(path[j])
    local dir = j%2==0 and 1 or -1
    local b = j<drop*.4 and 5 or j<drop*.7 and 4 or 3
    if j>drop-4 then
      c:px(u+dir,v,green[b+1])
      c:px(u+dir,v+1,green[b])
    else
      leaf(u,v,dir,b)
      if pink and j<drop*.7 then petals(u-dir,v,j<drop*.35 and 5 or 4) end
    end
  end
end

local function spray(x,y,r,pink)
  c:ellipse(x,y+2,r+1,r-2,green[1],true)
  c:ellipse(x,y,r,r-2,green[2],true)
  for v=r-3,3-r,-2 do
    local w=round(sqrt(r*r-v*v))-2
    for u=-w,w,3 do
      local dir = u<0 and -1 or 1
      local n = (u+v*5+x)%3
      local k = 6-(v>0 and 2 or 0)-(u>1 and 1 or 0)
      leaf(x+u,y+v-n,dir,k)
      if pink and n==1 then petals(x+u,y+v-1,v<1 and 5 or 4) end
    end
  end
end

local function planting()
  for _,p in ipairs({
    {11,48,-3,19,true},{17,48,3,12,false},{112,48,-1,12,true},
    {117,49,6,19,true},{9,99,1,16,true},{14,101,6,9,false},
    {42,100,-3,11,false},{84,99,7,17,true},{93,99,6,13,false},
    {183,99,4,12,true},{188,99,6,14,false},{15,139,-2,22,true},
    {23,139,-3,10,false},{55,139,3,13,true},{109,139,-5,18,true},
    {117,139,6,10,false},{199,138,-3,19,false},{205,138,3,16,true},
    {217,139,7,23,false},{221,142,8,12,false},{97,198,5,14,true}
  }) do vine(table.unpack(p)) end
  for _,p in ipairs({
    {10,47,5,true},{17,46,6,false},{25,49,4,false},
    {107,49,5,false},{116,47,6,true},{125,48,4,false},
    {10,99,6,false},{18,99,5,true},{26,100,4,false},
    {45,98,4,false},{80,99,5,false},{87,99,7,true},{97,100,5,false},
    {104,100,4,false},{178,100,5,true},{185,98,7,false},{192,101,5,true},
    {11,138,6,true},{20,139,8,false},{31,139,5,true},
    {54,140,4,true},{61,139,6,false},{69,140,4,false},
    {99,140,5,false},{107,138,7,true},{115,138,6,false},{123,140,4,false},
    {191,140,4,false},{199,139,6,false},{206,138,6,true},{216,140,7,false},
    {224,146,6,false},{231,151,5,false},
    {7,204,5,false},{96,200,7,true},{103,205,5,false},
    {94,209,6,false},{104,211,6,true},{114,212,4,false}
  }) do spray(table.unpack(p)) end
  for _,p in ipairs({
    {12,47},{9,51},{15,50},{117,43},{112,46},{115,50},{119,48},
    {13,96},{16,97},{20,94},{21,99},{83,96},{87,94},{89,99},{85,102},
    {189,96},{192,99},{188,102},{194,102},{15,134},{12,138},{9,141},
    {102,136},{107,134},{111,137},{106,141},{203,133},{209,135},{207,140},
    {214,136},{220,141},{96,198},{99,202},{105,207},{93,205},{95,211}
  }) do petals(p[1],p[2],5) end
  vine(83,101,-4,12,true)
  vine(112,139,5,17,true)
  vine(202,141,-4,15,true)
end

masonry()
booth(121,75,66,24)
booth(185,121,34,18)
booth(217,170,27,42)
lights()
galleries()
stairs()
counters()
planting()
return s

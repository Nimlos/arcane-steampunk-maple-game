-- Veyra. Summer above the lift market. Visual target: veyra-v3
-- Opaque 1152 × 360 elevation at one fifth of the camera's speed.
local palette = {table.unpack((require("palette")))}
local function ramp(name, codes)
  local colors = {}
  for hex in codes:gmatch("%x+") do
    local key = name .. (#colors + 1)
    colors[#colors+1] = key
    palette[#palette+1] = {key, "#" .. hex}
  end
  return colors
end

local sky = ramp("azure", [[
  008cde 0095e4 009dea 00a6ef 00aef1 03b6f4 08bdf5 10c6f7
  19ccf8 28d1fa 3ad7fb 52dcfe 6fe1fe 8be6ff a8ecff c5f3ff
]])
local sun = ramp("sun", [[
  30d2fa 4ad8fb 6cd9f7 87d9f3 a5deed bde2e7 d3e7df e7ebd1
  efe9bb fbeca4 fff192 fff6b0 fff9cd fffce9 fffffc
]])
local cloud = ramp("vapor", [[
  56b6ef 77c5f6 93d3fc acdefe bfe4ff d2ecff e1f4ff effaff fffbf2 fffffd
]])
local ice = ramp("ice", [[
  3398d6 45a9eb 5abadf 66bdf2 7eccf8 95d8ff b3e5ff d9f5ff f8fdff fffff9
]])
local cliff = ramp("chasm", [[
  3886bd 4099c5 4cadd3 65bbdc 76c8e8 8dd6f0 a1e0f8 bbeafd d3f2ff e4f8ff
]])
local moss = ramp("farleaf", "3ca5c3 48b9c1 70cebd a2e2bb ccfaaf")
local rock = ramp("slate", "244e85 2a679b 3585b5 49a1c9 69bfdc 9edbd9")
local grass = ramp("leaf", "137a8c 1aa17e 5abb61 a2d84b dfe942 fff352 fff9af")
local fall = ramp("spray", "118dd2 2fbbf1 57d3fb 93e9ff c8f9ff f9ffff")

local W,H = 1152,360
local sprite = px.sprite{w=W,h=H,palette=palette}
local c = sprite:layer("Heights")
local floor, abs, sin, sqrt = math.floor, math.abs, math.sin, math.sqrt
local min, max = math.min, math.max
local function round(x) return floor(x+.5) end
local function shade(r,t) return r[max(1,min(#r,round(t)))] end

-- Clear summer sky. Long spokes of light break through the warm aureole.
local sx,sy = 385,17
for y=0,90 do
  for x=0,W-1 do
    local curl = .32*sin(.057*x+.35*y)+.19*sin(.154*x+.44*y)+.17*sin(.029*x-.16*y)
    local air = 1.4+.247*y+curl
    local color = shade(sky,air)
    local u,v = x-sx,y-sy
    if abs(u)<75 and abs(v)<60 then
      local radius = sqrt(u*u+v*v)
      local angle = math.atan(v,u)
      local beam = max(0,sin(17*angle+.4*sin(7*angle)))^1.8
      local ray = max(0,sin(7*angle+1.9))^4
      local light = 18*math.exp(-radius/17) + (3.4*beam+3.1*ray)*max(0,1.55-radius/37)
      if light>=3 then
        color = shade(sun,light)
      else
        color = shade(sky,air+(12-air)*(light/3)^1.66)
      end
      if radius<7.6 then color = sun[15] end
    end
    c:px(x,y,color)
  end
end

-- Sculpt the cloud faces as overlapping rolls with a warm left shoulder.
-- The thin torn bottoms comb out into streamers in the high crosswind.
local function billow(x0,y0,rx,ry,value,base)
  for y=round(y0-ry-2),min(round(y0+ry+1),base) do
    for x=round(x0-rx-2),round(x0+rx+2) do
      local ruffle = .52*sin(.63*x-.81*y)+.46*sin(1.52*y-.21*x)+.51*sin(.23*x+.49*y)
      local u = (x-x0+.84*ruffle+.55*sin(.41*y+.21*x))/rx
      local v = (y-y0+.56*sin(1.1*x-.22*y)+.63*sin(.54*x+.22*y))/ry
      local z = 1-u*u-v*v
      if z>=0 then
        local sunward = -.78*u-.61*v+.71*sqrt(z)
        local cover = min(1,(base-y)/3)
        local light = sunward>.74 and 4 or sunward>.26 and 1.7 or -.15
        local shadeValue = value+light+cover+.54*ruffle-1.6
        c:px(x,y,shade(cloud,shadeValue))
      end
    end
  end
end
local function bank(x0,y0,k,depth,rolls)
  for i=1,#rolls,4 do
    local x,y,w,h = table.unpack(rolls,i,i+3)
    local cx,cy = x0+x*k,y0+y*k
    local tone = 4.4+min(1.9,abs(y)*.12)-depth
    local r,t = w*k,h*k
    local base = y0+round(.94*sin(.89*x+x0))
    billow(cx,cy,r,t,tone,base)
    if r>5 and t>4 then
      -- Neighbouring smaller curls interrupt the large faces.
      local side = sin(cx*.58+cy*.18)
      billow(cx-r*.62,cy-t*.31,r*.48,t*.57,tone+.21,base)
      billow(cx+r*.2,cy+t*(.42+.2*side),r*.57,t*.52,tone-.58,base)
      if side>0 then
        billow(cx+r*.65,cy-t*.37,r*.38,t*.42,tone-.7,base)
      end
    end
  end
end
local function cumulus(x,y,k,depth)
  local flank = sin(x*.34)
  bank(x,y,k,depth,{
    -19,-5,13,6, -12,-9,11,10, -9,-16+flank*4,8,8, 0,-20,10,10, 8,-15-flank*3,9,10, 15,-9,10,7,
    -2,-14,8,8, 7,-8,8,8, -14,-5,10,8, -5,-3,8,6, 14,-4,9,5,
    23,-7-flank*4,7,8, 29,-5,6,5, 23,-2,7,5, -24,-3,8,5, -32,-2,6,2,
    -4,-1,6,4, 6,-1,5,4, 32,-1,8,2,
  })
end
local function plume(x,y,k,depth)
  bank(x,y,k,depth,{
    -12,-1,10,3,-4,-4,8,5,1,-7,7,7,7,-4,6,5,1,-2,5,3,
    13,-3,5,4,17,-1,9,2,-9,-1,6,2,
  })
end
local function trail(x,y,n,rise,light)
  for i=0,n do
    local v = y-rise*i/n
    local bend = sin(.59*i+x)*.54+.38*sin(1.36*i+y)
    local t = 1.4*sin(math.pi*i/n)+bend
    if t>.35 then
      c:px(x+i,v,shade(cloud,light+t))
      if t>1 then c:px(x+i,v-1,shade(cloud,light+t+1)) end
      if t>1.8 then c:px(x+i,v-2,shade(cloud,light+t)) end
    end
  end
end
for _,w in ipairs({
  {4,22,47,12,2},{61,21,26,6,3},{145,32,31,5,4},{210,5,22,-4,4},
  {263,39,63,13,3},{302,12,38,10,1},{350,8,28,-1,3},{408,30,48,-3,5},
  {414,27,19,4,6},{450,12,21,-4,3},{461,4,26,-4,6},
  {542,36,39,6,5},{542,19,34,4,5},{576,11,18,5,4},{611,27,20,5,1},
  {666,36,33,9,6},{680,21,40,2,4},{729,10,44,13,1},{754,33,45,7,5},
  {822,18,42,18,3},{871,39,34,8,4},{933,15,34,9,3},{1050,28,47,7,3},
  {1091,35,34,5,6},
}) do trail(table.unpack(w)) end
cumulus(17,35,1.1,.2)
plume(48,20,.78,.3)
cumulus(155,30,.93,0)
plume(226,27,.56,.4)
cumulus(309,33,1.14,.1)
plume(341,35,.77,.5)
bank(431,31,1,-.28,{
  -24,-4,10,4, -17,-8,8,7, -13,-13,7,6, -6,-17,9,10, 4,-17,11,11,
  11,-17,8,8, 11,-9,9,8, -8,-9,10,8, 1,-14,8,7, -5,-6,9,7,
  -20,-3,8,5, 6,-5,9,9, 17,-6,8,6, 25,-8,7,6, 25,-3,8,5,
  32,-2,7,2, -11,-2,10,5, 13,-3,6,4, 2,-2,7,5,
})
trail(408,32,22,-1,5)
trail(436,33,14,0,4)
trail(457,28,18,-2,6)
plume(486,41,.58,.1)
plume(548,36,.57,.4)
plume(564,17,.85,0)
plume(679,37,.63,.3)
cumulus(708,21,.62,.1)
plume(730,18,.73,.4)
plume(763,33,1.08,.1)
cumulus(798,28,.88,.2)
cumulus(877,28,1.16,.2)
plume(956,30,.92,.3)
cumulus(1068,30,.92,0)
plume(1143,29,.83,0)

-- Sunlit ridges. The distant row is almost lost in the sky at the saddle.
local function edge(points)
  local roof,slope = {},{}
  for i=1,#points-2,2 do
    local x,y,x1,y1 = table.unpack(points,i,i+3)
    local rise = (y1-y)/(x1-x)
    for u=x,x1-1 do
      roof[u] = round(y+rise*(u-x)+.64*sin(.7*u)+.43*sin(1.33*u))
      slope[u] = rise
    end
  end
  return roof,slope
end
local function peaks(profile,back)
  local roof,slope = edge(profile)
  for x=0,W-1 do
    local high = roof[x]+(back and 5 or 6)
    for y=high,100 do
      local d = y-high
      local u = x+d*(.44+.51*sin(x*.084))+.66*sin(.71*y+.23*x)
      local facet = sin(.48*u)+.57*sin(1.18*u)+.37*sin(.99*y+.97*x)
      local iceLine = 2.6+1.42*facet-2.9*slope[x]
      local value = 3.8-3.1*slope[round(u)]+facet
      if d<iceLine then value = value+3.1 end
      if d<1 then value = 10 end
      if d>7 then value = value+(7-value)*min(1,(d-7)/15) end
      if back then value = 5+value*.51 end
      c:px(x,y,shade(ice,value))
    end
  end
end
peaks({
  -60,46, 16,37, 47,49, 80,36, 104,46, 118,45, 154,38, 172,49, 204,41, 214,43,
  238,33, 263,44, 304,42, 324,37, 358,50, 381,44, 392,46, 409,38, 434,47,
  467,48, 478,44, 500,49, 531,40, 547,42, 579,37, 611,47, 635,34, 659,46,
  679,38, 686,42, 699,39, 717,44, 742,34, 776,43, 811,37, 831,43, 871,40,
  916,46, 939,38, 976,47, 1002,42, 1026,46, 1039,41, 1096,47, 1133,40, 1216,49,
},true)
peaks({
  -60,55, 2,51, 35,41, 58,57, 78,47, 91,51, 104,44, 123,48, 149,57, 183,47, 210,52,
  220,48, 236,45, 253,54, 280,38, 312,58, 335,45, 347,51, 375,40, 401,55, 423,43,
  432,47, 443,42, 468,55, 478,47, 493,52, 518,44, 541,50, 566,43, 581,48, 603,46,
  619,56, 642,46, 656,50, 671,42, 677,46, 691,41, 707,54, 733,37, 753,45, 774,40,
  796,49, 823,46, 849,51, 876,43, 903,51, 923,43, 948,48, 977,37, 993,42, 1019,53,
  1040,48, 1070,54, 1094,42, 1111,45, 1130,53, 1216,46,
},false)

-- Warm grassy lips above the cool gorges. The broken vertical planes
-- disappear at different depths where vapour gathers in the clefts.
local function gorge(profile,base,limit)
  local roof,slope = edge(profile)
  for x=0,W-1 do
    local y0 = roof[x]
    for y=y0,limit do
      local d = y-y0
      local u = x-d*.043+1.2*sin(.16*y+.24*x)+.85*sin(y*.072+x*.34)
      local spur = .66*sin(.53*u)+.47*sin(1.12*u)+sin(.22*u+.021*y)
      local haze = min(1,d/(112+16*sin(.033*u)+8*sin(.14*x)))
      local val = base+spur-.48*sin(.43*y-.27*u)+.55*sin(.089*u)
      c:px(x,y,shade(cliff,val+(9-val)*haze))
    end
    if abs(slope[x])<.54 then
      local b = sin(x*.63)+.83*sin(x*.37)+.46*sin(x*1.72)
      c:line(x,y0-1,x,y0+round(1.73+b),moss[1])
      c:line(x,y0-1,x,y0+round(1+b*.62),shade(moss,2.4+.68*b))
      c:px(x,y0-1,shade(moss,4+.52*b))
    end
  end
  return roof
end
local function spring(ledge,left,width,length)
  for i=0,width-1 do
    local x = left+i
    local t = ledge[x]-1
    local ripple = sin(x*1.42)+.45*sin(x*2.39)
    for v=0,length do
      local spark = .47*sin(v*.43-.8*i)+.45*sin(v*1.4+.4*x)
      local glow = 6+ripple+spark+v/length*2
      if i==0 or i==width-1 or v<2 then glow = 9+spark end
      if v<length*.79 or spark<.53 then c:px(x,t+v,shade(cliff,glow)) end
    end
  end
end
local highRim = gorge({
  -20,84, 36,67, 87,74, 122,66, 138,67, 155,73, 195,74, 211,80, 265,71, 279,75,
  305,67, 352,65, 392,78, 427,70, 444,72, 462,68, 522,78, 541,74, 585,81, 610,68,
  638,68, 650,75, 693,73, 724,67, 752,69, 789,64, 793,67, 849,75, 920,64, 963,73,
  987,72, 1039,67, 1067,68, 1092,78, 1143,68, 1190,65,
},4.6,262)
for _,source in ipairs({
  {73,4,52},{78,2,41},{148,7,56},{191,3,36},{226,10,64},{238,3,59},
  {393,6,59},{403,2,63},{493,7,96},{504,3,86},{554,13,97},{570,4,92},
  {609,7,73},{623,4,82},{721,4,45},{806,5,39},{925,8,75},{941,5,71},
  {972,2,70},{1009,6,68},{1107,4,52},
}) do spring(highRim,table.unpack(source)) end
local lowRim = gorge({
  -18,99, 34,90, 51,94, 55,127, 86,129, 97,140, 123,136, 130,110, 178,104, 189,123,
  230,131, 244,158, 275,170, 291,124, 311,119, 331,96, 362,95, 370,128, 419,133,
  449,185, 494,185, 524,242, 576,254, 629,226, 657,191, 697,183, 703,143, 728,146,
  738,120, 775,108, 786,124, 814,112, 819,90, 867,83, 888,102, 917,107, 932,174,
  971,197, 1011,179, 1043,119, 1076,123, 1085,101, 1145,92, 1167,105,
},3.6,H-1)
for _,source in ipairs({
  {38,6,78},{66,11,92},{79,3,86},{142,4,84},{176,4,95},{205,8,86},{215,4,85},
  {257,6,61},{323,7,93},{384,5,93},{389,2,89},{458,7,72},{475,10,70},
  {660,5,53},{668,3,48},{718,6,108},{756,4,106},{837,6,98},{904,8,105},
  {950,6,68},{964,9,79},{1001,8,78},{1064,6,72},{1123,12,105},
}) do spring(lowRim,table.unpack(source)) end

-- Several smaller swells roll over the big bank at the foot of the falls.
-- Leave dark pockets between them, especially under the market.
local function swell(x,y,r,light)
  local function curl(cx,cy,w,h,shadeValue)
    billow(cx,cy,w,h,shadeValue,H)
    for i=1,5 do
      local phase = .075*cx+i*3.86
      local u,v = sin(phase),sin(phase+.5*math.pi)
      local radius = w*(.22+.07*sin(i*.36+cx*.59))
      billow(cx+w*u*.76,cy+h*v*.75,radius,radius*.92,shadeValue-.68*v,H)
    end
  end
  curl(x,y,r*1.28,r,light)
  for i=-2,2 do
    local u = x+i*r*.45
    local v = y+r*(.29+.33*sin(.26*x+i*2.1))
    local w = r*(.43+.16*sin(.64*x-.9*i))
    curl(u,v,w,w*.96,light-.28*i-.41)
  end
end
for _,swellShape in ipairs({
  {20,252,31,5.3},{84,273,33,4.4},{139,244,24,5.9},{193,248,35,5.1},
  {269,258,23,4.8},{314,266,27,5.1},{355,240,21,5.4},{395,237,19,4.6},
  {427,244,18,4.7},{466,262,24,5.0},{537,281,34,4.9},{601,285,33,4.7},
  {680,272,32,5.5},{747,244,31,5.7},{811,243,21,4.5},{866,268,22,4.9},
  {909,241,26,5.4},{966,259,34,5.2},{1022,269,29,4.6},{1087,258,31,4.3},
  {1139,254,26,5.6},
}) do swell(table.unpack(swellShape)) end
for row=0,3 do
  for i=0,20 do
    local x = i*59+12*sin(row+i*.34)
    local y = 285+row*34+16*sin(.017*x+row*.88)+9*sin(i+row)
    local radius = 30+6*sin(3.21*i+.72*row)
    swell(x,y,radius,4.62-row*.62+sin(i+row*.74))
  end
end

-- Split slate hanging beneath the turf. A few chips float just below
-- the long keel. The short pale face is on the left of each blade.
local function shard(x,y,w,h,lean,lift)
  local left = round(w*.28)
  local split = round(w*.49)
  local foot = x+lean+split
  local narrow = min(3,floor(h/5))
  c:poly({{x,y},{x+w,y-2},{x+w-1,y+round(h*.5)},{foot+1,y+h-2},
    {foot,y+h},{foot-narrow,y+h-2},{x+1,y+round(h*.6)}},shade(rock,1+lift))
  c:poly({{x,y+1},{x+split,y},{x+left,y+floor(h*.49)},
    {foot-1,y+h-2},{x+1,y+round(h*.56)}},shade(rock,3+lift))
  c:poly({{x+split+2,y},{x+w-1,y},{x+w-2,y+round(h*.36)},
    {foot,y+h-3},{x+left+1,y+round(h*.53)}},shade(rock,2+lift))
  c:line(x+1,y+1,x+1,y+floor(h*.33),shade(rock,4+lift))
  if h>9 then
    c:line(x+left+1,y+floor(h*.56),foot-1,y+h-4,shade(rock,4+lift))
    c:line(x+w-2,y+3,x+w-4,y+6,shade(rock,3+lift))
  end
  if h>16 then
    c:poly({{x+1,y+4},{x+left,y+2},{x+split,y+2},
      {x+left+1,y+7},{x+2,y+9}},rock[4])
    c:line(x+1,y+5,x+left,y+3,rock[5])
    c:line(x+left+2,y+10,foot-1,y+h-5,rock[3])
  end
end

-- Water parts on its way down and disappears in the ridge haze.
local function stream(x,y,w,h)
  for v=0,h do
    local spray = sin(v*.63+x)*.58+sin(v*1.1)*.29
    for u=0,w-1 do
      local light = (u==0 or u==w-1) and 5.7 or 2.4
      if v<3 then light = 6-v*.5 end
      if v<h*.75 or (u+v+x)%7<5 then
        c:px(x+u,y+v,shade(fall,light+spray+.49*sin(2.4*u+.52*v)))
      end
    end
    if v>5 and (v+x)%9==2 then c:px(x+w+1,y+v,fall[5]) end
  end
  c:line(x-2,y,x+w-1,y,fall[6])
  c:line(x-1,y+1,x+w-2,y+1,fall[5])
  if w>2 then
    c:line(x-3,y-1,x,y-1,fall[5])
    c:line(x+w-1,y+1,x+w,y+3,fall[4])
  end
end
local function stone(x,y,w,rise,light,crags,spouts)
  local function lip(u)
    return y-round(rise*u/w+sin(math.pi*u/w)+.36*sin(.66*u))
  end
  for i=1,#crags,4 do
    local u,a,b,l = table.unpack(crags,i,i+3)
    shard(x+u,lip(u)+1,a,b,l,light)
  end
  for u=0,w do
    local t = lip(u)
    local blade = sin(u*.8+x)+.63*sin(u*1.68)+.58*sin(u*2.9)
    local hanging = round(2.6+blade)
    c:line(x+u,t,x+u,t+hanging,shade(grass,2-.7*blade))
    c:px(x+u,t+1,shade(grass,4.4+blade))
    c:px(x+u,t,shade(grass,5.9+.45*blade))
    if blade>.9 then c:line(x+u,t-1,x+u+1,t-2,grass[6]) end
    if blade>1.3 then c:px(x+u,t+hanging-1,grass[4]) end
  end
  for i=3,w-3,7 do
    local t = lip(i)
    if sin(i+x)>-.42 then
      c:line(x+i,t+1,x+i+2,t,grass[6])
      c:line(x+i,t-2,x+i+2,t-3,grass[5])
    else
      c:line(x+i-1,t+3,x+i,t+1,grass[4])
    end
  end
  for _,spout in ipairs(spouts) do
    local u,a,b = table.unpack(spout)
    stream(x+u,lip(u)+1,a,b)
  end
end
stone(82,17,42,5,.25,{
  1,9,7,0, 5,11,14,1, 21,12,16,1, 31,8,7,-1, 13,12,19,0, 24,5,11,1,
},{{8,3,28}})
stone(139,33,19,2,1,{
  1,6,6,1, 12,5,5,0, 6,8,11,0,
},{})
stone(181,16,36,3,.6,{
  2,8,9,0, 7,9,11,1, 12,12,19,1, 23,10,7,0, 20,6,14,-1,
},{{24,2,19},{28,1,15}})
stone(266,18,16,2,1,{
  1,6,5,1, 6,6,8,0, 10,4,4,0,
},{})
stone(453,36,24,3,1,{
  1,7,6,0, 13,8,8,0, 6,10,12,1, 14,4,9,-1,
},{})
stone(488,18,51,6,0,{
  2,10,7,0, 9,10,14,2, 27,11,12,1, 35,10,10,0, 43,7,6,0,
  16,13,22,0, 13,8,11,0, 24,7,16,-1, 29,7,10,-1,
},{{31,2,34},{38,4,37}})
c:line(493,18,501,16,grass[6])
c:line(499,18,504,17,grass[5])
c:line(498,21,501,18,grass[4])
c:line(508,16,512,15,grass[7])
c:line(507,18,513,17,grass[4])
c:line(511,20,512,18,grass[5])
c:line(500,32,501,33,rock[3])
c:px(500,33,rock[4])
c:line(515,32,515,34,rock[3])
c:px(516,32,rock[4])
stone(657,13,23,3,.8,{
  1,7,6,0, 13,8,7,-1, 6,9,11,0,
},{})
stone(701,27,32,4,.6,{
  1,7,7,1, 7,9,14,1, 14,9,10,0, 22,8,8,-1, 12,6,11,1,
},{{14,2,17},{24,1,12}})
stone(917,26,22,3,.75,{
  1,6,8,0, 7,8,12,0, 12,8,7,0,
},{})
stone(1008,17,32,3,.5,{
  1,9,8,0, 7,9,10,-1, 11,12,17,1, 20,6,12,0, 24,6,7,0,
},{{6,2,24}})
stone(1101,15,28,2,.75,{
  1,6,5,0, 5,9,9,0, 12,8,16,0, 18,9,7,-1,
},{})
return sprite

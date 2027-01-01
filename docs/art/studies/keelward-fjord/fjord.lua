-- Keelward. A high winter sun and a long view up the glacial inlet.
-- Visual target: keelward-v1
-- Side elevation, 1152 x 260. One far plane behind the hanging dry dock.
local palette = {table.unpack((require("palette")))}
local function ramp(name, shades)
  local colors = {}
  for i, hex in ipairs(shades) do
    colors[i] = name .. i
    palette[#palette+1] = {colors[i], "#" .. hex}
  end
  return colors
end
local sky = ramp("sky", {
  "609ff0","66a5f3","6baaf5","70aff7","76b3f8","7ab7fa","81bcfb","88c1fb",
  "90c6fc","97cbfc","9ecffd","a5d3fd","acd7fe","b3dbfe","b9dffe","c0e2fd",
})
local cloud = ramp("cloud", {
  "99c9fb","acd5ff","bbddff","cee6ff","e0efff","f2f6ff","fffaf6",
})
local halo = ramp("halo", {
  "80b6fa","89bafb","96c0fe","a7c7ff","b8cbff","c5cffe","d1d2fb","ded5f7",
  "e9d8f1","f1dbe9","fcdee0","ffe5d4","ffebc5","fff3c8","fffbdd","fffff6",
})
local snow = ramp("snow", {
  "4975ad","568ac2","629cda","78afe7","8cc1ee","a4d2f9","bae0fd","d1edff",
  "e9f8ff","fffef6",
})
local stone = ramp("stone", {
  "45638e","50729f","557fb1","6090c0","73a2d0","88b5de","a0cbeb","bdddf9","d5eaff",
})
local fir = ramp("fir", {"2d5a78","376b8c","4682a5","5498b0","79b1be","b3d1c9","dee3bd"})
local lake = ramp("lake", {
  "267faf","298ebb","2b9bc6","32a5cf","43b6d9","52c4e1","68d2e8","8adef1",
  "afeafa","d1f6fc","f4ffff",
})

local W,H,shore = 1152,260,209
local s = px.sprite{w=W,h=H,palette=palette}
local c = s:layer("Keelward inlet")
local floor, abs, sin, min, max = math.floor, math.abs, math.sin, math.min, math.max
local function round(t) return floor(t + .5) end
local function tint(colors, value) return colors[max(1,min(#colors,round(value)))] end
local function plane(color, path)
  local p = {}
  for i=1,#path,2 do p[#p+1] = {path[i],path[i+1]} end
  c:poly(p,color)
end
local function dash(x,y,n,color)
  c:line(x,y,x+n-1,y,color)
end

-- Morning light. The crosswind combs the high vapour to the right.
local sunX,sunY = 338,31
for y=0,shore-1 do
  for x=0,W-1 do
    local u = floor((x+y*2)/7)
    local v = floor(y/4)
    local streak = .33*sin(23*u+47*v)+.45*sin(.12*x+.44*y)+.35*sin(.046*x+.24*y)
    local color = tint(sky, 2+.071*min(y,119)+streak+2.6*math.exp(-((x-322)/174)^2))
    if abs(x-sunX)<78 and y<102 then
      local dx,dy = x-sunX, y-sunY
      local d = math.sqrt(dx*dx+dy*dy)
      local angle = math.atan(dy,dx)
      local rays = max(0,sin(17*angle+.52*sin(13*angle)))^3
      local glint = max(0,sin(9*angle+1.6))^5
      local glow = 20*math.exp(-d/26)+(1.67*rays+2.07*glint)*max(0,1.3-d/31)+streak*.36
      if glow>1+y*.027 then color = tint(halo,glow) end
    end
    c:px(x,y,color)
  end
end
c:circle(sunX,sunY,7,halo[16],true)

-- Each cloud is a string of overlapping billows, stretched by the wind.
-- Sample their common edge so the scallops merge into a single shadow.
local function vapor(x0,y0,wind,depth,puffs)
  local first,last = puffs[1]-puffs[3], puffs[#puffs-3]+puffs[#puffs-1]
  for x=first,last do
    local wave = .59*sin(.43*x)+.44*sin(.79*x+y0)+.23*sin(1.9*x)
    local center = y0+(x-x0)*wind+wave
    local top,base = 200,-50
    for i=1,#puffs,4 do
      local cx,cy,w,h = table.unpack(puffs,i,i+3)
      local a = (x-cx)/w
      if abs(a)<1 then
        local r = math.sqrt(1-a*a)*h
        top = min(top,cy-r)
        base = max(base,cy+r*.57)
      end
    end
    local edge = round(center+top)
    local foot = round(center+base+.38*sin(.86*x))
    for y=edge,foot do
      local wisps = sin(.48*x+1.28*y)*.68+sin(.22*x+.13*y)*.51+sin(.83*x+.55*y)*.39
      local k = 6.7-(y-edge)*4.5/max(4,foot-edge+1)+wisps-depth
      if y==foot then k=k-1.6 end
      c:px(x,y,tint(cloud,k))
    end
  end
end
-- High streamers. Leave a long clear opening over the keel.
vapor(0,35,-.18,.4, {7,1,37,5, 23,-4,12,10, 36,-3,14,13, 54,-3,19,7, 77,0,31,5, 104,-1,50,2})
vapor(88,41,-.22,.7, {88,1,20,2, 102,0,11,5, 123,0,26,4, 142,-2,31,3, 184,-1,19,2})
vapor(193,29,-.25,.2, {194,2,23,3, 211,-1,24,7, 223,-3,12,10, 229,-6,9,10, 248,-2,21,5, 271,-1,38,2})
vapor(283,23,-.33,0, {283,0,15,3, 298,-4,12,6, 310,-3,14,4, 318,0,9,2})
vapor(371,36,.12,-.1, {371,0,11,3, 377,-1,6,4, 389,0,12,3, 403,1,15,1})
vapor(451,43,-.29,.1, {448,0,26,2, 466,-1,9,4, 473,0,15,2, 496,-1,9,1})
vapor(532,48,-.33,.25, {525,0,32,2, 538,-2,17,5, 545,-4,7,9, 551,-5,9,10, 565,-2,22,5,
  579,1,24,2, 597,-2,15,4, 611,-1,23,4, 628,0,28,2})
vapor(569,43,-.31,1.9, {574,0,23,2, 588,-1,10,3, 606,0,32,1})
vapor(793,49,-.32,.6, {789,-2,28,2, 806,-2,15,5, 818,-1,22,4, 841,-2,11,5, 854,0,30,3, 878,-2,24,2})
vapor(861,22,-.33,1.2, {860,2,18,2, 877,0,15,6, 891,-2,19,4, 918,0,36,3})
vapor(969,38,-.22,.7, {961,0,44,2, 984,-2,20,6, 998,0,11,4, 1026,1,26,3})
vapor(1096,18,-.21,.2, {1086,0,24,3, 1104,0,15,7, 1114,-3,9,9, 1128,-6,26,8, 1167,0,46,6})
-- Loose tails catching the light above the main cloud banks.
for _,w in ipairs({
  {48,34,32,3}, {63,33,19,3}, {168,22,14,2}, {196,31,31,4}, {255,18,17,3},
  {375,41,12,1}, {432,42,19,5}, {482,39,9,3}, {495,50,19,4}, {513,47,10,3},
  {586,24,11,2}, {596,22,18,5}, {598,36,23,5}, {645,22,33,8}, {756,49,21,5},
  {797,51,21,4}, {891,35,18,4}, {919,31,13,2}, {1005,38,26,4}, {1053,24,13,2},
}) do
  local x,y,n,h = table.unpack(w)
  c:line(x,y,x+round(n*.61),y-round(h*.63),cloud[3])
  c:line(x+round(n*.71),y-round(h*.74),x+n,y-h,cloud[5])
end

-- Cumulus behind the alpine wall and lighter spindrift in the saddle.
vapor(31,77,-.05,-.2, {6,1,34,11, 19,-8,21,16, 44,-3,27,10, 73,1,40,9, 114,3,39,4})
vapor(108,96,.07,.5, {106,2,34,5, 135,-2,30,6, 152,-5,18,11, 169,-1,22,9,
  202,-4,26,8, 228,0,48,7, 286,2,45,4})
vapor(352,74,.07,-.15, {287,-1,39,7, 313,-2,17,14, 328,-2,21,11, 344,0,18,7, 368,1,27,6, 403,2,24,2})
vapor(390,99,-.12,.8, {338,1,28,3, 357,-1,25,8, 392,-3,24,7, 424,2,41,6, 462,-1,14,4})
vapor(478,136,.05,.6, {449,-1,47,9, 468,-4,30,11, 498,0,37,6, 536,1,20,3})
vapor(649,153,-.08,1.4, {512,0,47,5, 546,-4,19,9, 576,0,29,6, 611,-1,30,5,
  643,0,29,6, 664,-2,18,11, 694,-1,27,11, 746,1,65,8})
vapor(766,92,-.17,.7, {716,0,41,4, 754,-3,18,8, 776,-1,23,6, 800,-2,33,7, 852,0,49,6})
vapor(913,63,-.13,-.1, {866,0,39,4, 906,-1,33,9, 916,-5,17,9, 949,-1,25,6, 976,1,42,5})
vapor(1072,84,-.09,.6, {1026,0,49,6, 1066,-4,27,8, 1094,-2,23,11, 1121,-8,24,16, 1150,1,43,11})

-- Break each crest into sunlit shoulders and shadowed gullies. Along a
-- shoulder the rock splits into ribs whose tilt follows the high ridge.
local function skyline(path)
  local roof,slope = {},{}
  for i=1,#path-2,2 do
    local x,y,x1,y1 = table.unpack(path,i,i+3)
    local rise = (y1-y)/(x1-x)
    for u=x,x1-1 do
      roof[u] = round(y+(u-x)*rise+.49*sin(.67*u+y*.4)+.32*sin(1.39*u))
      slope[u] = rise
    end
  end
  return roof,slope
end
local function range(path, lean, depth, shade, mist)
  local roof,slope = skyline(path)
  for x=0,W-1 do
    local top = roof[x]
    local drift = lean+.21*sin(.065*x+depth)+.13*sin(.129*x)-.18*slope[x]
    for y=top,shore-1 do
      local d = y-top
      local haze = min(1,max(0,(d/depth-.39)*1.46))
      local a = x+drift*d+.76*sin(x*.32+y*.45)+.39*sin(y*1.1-.37*x)
      local face = slope[round(a)] or slope[x]
      local rib = sin(.48*a)+.52*sin(1.27*a+.17*y)+.38*sin(.86*y+.69*a)
      local ridge = sin(.13*a-.04*y)+.52*sin(.26*a+.13*y)
      local ice = (1.3+ridge+.6*sin(.61*x+.31*y)+.47*rib)*depth*.106
      local tone = 5.2-2.8*face+rib+.58*ridge
      if d < ice-4*face then tone=tone+2.35 end
      if d==0 then tone=10 elseif d==1 then tone=max(8,tone) end
      c:px(x,y,tint(snow,max(shade,tone)*(1-haze)+mist*haze))
    end
  end
end
-- High country. The outer districts frame the two tall massifs.
range({
  -48,75, 4,91, 24,76, 35,83, 53,74, 74,65, 87,73, 113,53, 121,55, 134,63, 143,59,
  176,84, 193,88, 212,76, 226,78, 244,67, 262,73, 296,98, 317,96, 330,87, 364,111,
  394,116, 412,124, 425,123, 452,144, 460,143, 476,169, 486,178, 497,173, 519,182, 530,184,
  543,177, 553,181, 561,178, 575,171, 593,179, 610,175, 629,181, 653,172, 669,177, 695,141,
  718,134, 731,122, 740,126, 769,104, 784,108, 796,89, 821,85, 844,73, 858,77,
  886,61, 907,75, 944,59, 954,66, 974,56, 997,69, 1008,68, 1024,79, 1040,77,
  1054,66, 1074,80, 1104,71, 1131,57, 1158,73, 1207,79,
},-.28,53,6,8)

range({
  -49,62, 12,96, 28,94, 44,83, 58,85, 73,69, 94,77, 117,58, 124,48, 132,52,
  142,54, 153,70, 165,73, 176,85, 186,85, 229,106, 250,95, 254,97, 267,83,
  278,78, 296,89, 328,110, 343,111, 371,121, 378,118, 394,129, 416,132, 442,153,
  454,151, 482,182, 504,184, 518,180, 531,174, 541,180, 550,182, 562,187,
  572,183, 586,186, 597,182, 613,173, 626,179, 640,182, 653,180, 667,182,
  688,152, 702,147, 714,136, 727,140, 746,119, 765,113, 781,101, 791,104,
  813,95, 822,99, 844,84, 850,71, 857,69, 877,51, 886,48, 893,39, 901,48,
  913,54, 927,75, 943,78, 957,69, 968,70, 987,52, 995,53, 1008,67, 1019,70,
  1039,96, 1060,99, 1078,84, 1095,87, 1112,76, 1140,91, 1167,71, 1215,73,
},-.23,59,2.7,7)

range({
  -42,91, 11,112, 23,96, 34,99, 49,90, 69,98, 85,96, 96,88, 115,98,
  125,91, 140,77, 174,99, 192,106, 204,104, 223,115, 238,117, 271,104, 280,96,
  304,115, 314,111, 327,118, 341,132, 367,137, 388,133, 401,144, 420,149, 436,160,
  453,161, 465,175, 478,180, 486,190, 509,199, 568,202, 623,203, 664,199,
  679,184, 694,171, 723,149, 739,154, 767,133, 784,130, 812,114, 825,109, 839,95,
  856,97, 867,93, 881,80, 896,91, 917,95, 935,83, 942,90, 961,94, 983,75, 997,81,
  1017,92, 1029,98, 1044,113, 1054,114, 1078,104, 1100,110, 1128,94, 1175,110,
},.18,49,3,7.3)

-- The low cirque appears in the narrow gap between the cradle and the water.
range({
  -22,100, 19,130, 43,126, 56,131, 77,118, 103,110, 126,123, 167,130,
  207,115, 246,136, 260,148, 278,143, 295,128, 303,131, 323,124, 369,149,
  403,151, 431,166, 443,167, 468,184, 511,196, 550,185, 564,191, 573,190,
  596,182, 613,187, 629,184, 648,190, 668,184, 682,186, 720,163, 745,158,
  777,142, 792,144, 810,130, 836,138, 881,105, 897,108, 908,114, 942,101,
  965,116, 998,105, 1030,124, 1074,126, 1107,100, 1142,110, 1196,86,
},-.26,36,3.8,6.6)

-- Windswept ice fields. Each tongue bends over a lip of blue ice.
local function glacier(x,y,k)
  local function facet(t,a)
    local p = {}
    for i=1,#a,2 do
      p[i] = round(x+a[i]*k)
      p[i+1] = round(y+a[i+1]*k)
    end
    plane(snow[t],p)
  end
  facet(8,{0,32, 13,27, 38,24, 53,19, 62,19, 84,12, 100,0, 94,10, 78,21,
    60,27, 50,35, 29,34, 20,42, 18,36, 11,39})
  facet(10,{0,32, 12,28, 37,24, 52,19, 66,18, 83,12, 100,0, 89,11, 76,15,
    84,14, 63,22, 56,22, 46,26, 22,27, 11,31})
  facet(7,{54,26, 70,20, 85,17, 74,21, 64,23, 58,27, 51,30})
  facet(5,{52,29, 66,24, 58,27, 48,35})
  facet(6,{27,31, 44,28, 38,32, 27,35, 21,41})
  facet(10,{7,31, 28,30, 43,28, 32,30, 19,32, 14,34, 12,32})
  facet(5,{11,35, 14,34, 13,38, 17,34, 17,36, 11,40})
  facet(4,{19,36, 23,32, 26,32, 20,40})
  facet(7,{32,33, 41,29, 37,33})
  facet(10,{39,33, 48,30, 45,33})
end
glacier(17,63,.95)
glacier(64,85,.66)
glacier(170,82,.94)
glacier(290,110,.48)
glacier(792,52,.94)
glacier(865,80,.62)
glacier(1013,79,1.30)
glacier(505,175,.26)
glacier(567,176,.43)

-- Dark spruce on the ledge. Isolated trees at the edge catch more snow
-- than the tall, close ranks behind them.
local function spruce(x,y,h,t)
  local dark = tint(fir,t)
  local mid = tint(fir,t+1)
  c:line(x,y-h,x,y,dark)
  for i=2,h-1 do
    local branch = floor(i*.26)-((i>6 and (h-i)%4==3) and 1 or 0)
    local v = y-h+i
    c:line(x-branch,v,x+branch,v,dark)
    if branch>0 and i>4 then
      c:px(x-branch,v,mid)
      if branch>1 and (h-i)%4==1 then
        c:line(x-branch,v,x-1,v-1,tint(fir,t+1.3))
        if (x-i)%5<2 then c:px(x-branch,v-1,snow[7]) end
      end
    end
  end
end

-- A broken snow shelf above vertical slate. The snow runs farther down
-- a sunward fracture. At the waterline spray softens the lowest rocks.
local function cliff(path,tilt,air,trees)
  local roof = skyline(path)
  local start,stop = path[1],path[#path-1]-1
  if trees>0 then
    for i=1,2 do
      for x=start+1+i,stop-2,2 do
        local y = roof[x]
        local wood = .39*sin(.042*x+air)+.39*sin(.111*x)+.22*sin(.31*x)
        local stand = .56*sin(17*x+37*i)+.44*sin(153*x+3*air)
        if wood*1.19+stand>.26 and abs(roof[x-2]-roof[x+2])<=4 and (x<581 or x>651) then
          local h = min(trees,(shore-y)*.39)*(1+.44*stand)*(.57+.14*i)
          if h>2 then spruce(x,y+1,round(h),air+3-i*1.1) end
        end
      end
    end
  end
  for x=start,stop do
    local top = roof[x]
    local ledge = 2.45+.89*sin(x*.21)+.53*sin(x*.63)+.4*sin(1.63*x)+.87*sin(x*.113)
    for y=top,shore-1 do
      local d = y-top
      local a = x+tilt*d+1.08*sin(y*.26+x*.14)+.69*sin(.57*y+.31*x)
                +.16*d*sin(.022*x+.013*y)+1.4*sin(x*.53+y*.08)
      local fault = sin(.173*a+.76*sin(a*.33))+sin(.53*a-.065*y)*.72+.57*sin(.81*a)
      local block = .86*sin(.092*a+.53*sin(.23*a))
      local grain = .43*sin(.29*x+.48*y)+.29*sin(.73*x-.16*y)+.26*sin(.68*y+.52*x)
      local light = 4.35+air+1.05*block+1.13*fault+grain
      local haze = max(0,1-(shore-y)/29)
      local color = tint(stone,light+(7.5-light)*haze*.7)
      local ice = ledge+max(0,fault+block-1)*4
      if d<=ice then
        color = tint(snow,10-.55*d+fault+.34*block)
        if d==0 then color=snow[10] end
        if d>0 and block+grain>.54 and fault<.66 then color=tint(fir,6.1+fault) end
      elseif d<=ice+1 and fault<0 then
        color = tint(stone,light-.84)
      elseif d>9 and grain+fault>1.63 and block>.53 then
        color = tint(snow,6+grain+air)
      end
      c:px(x,y,color)
    end
  end
end
cliff({
  -15,102, 2,105, 13,111, 32,117, 41,117, 57,137, 83,145, 104,146, 127,154,
  144,155, 169,147, 176,147, 188,140, 212,136, 232,129, 249,127, 280,134,
  306,134, 345,150, 360,149, 379,157, 394,157, 414,167, 432,169, 460,181,
  489,183, 516,192, 530,199, 548,203, 560,210,
},-.22,1.9,5)
cliff({
  557,210, 570,207, 589,200, 604,191, 621,186, 636,185, 650,183, 667,184,
  689,178, 715,166, 724,166, 738,157, 764,148, 782,148, 815,140, 836,138,
  864,144, 889,135, 917,134, 947,126, 951,120, 967,116, 1007,117, 1030,129,
  1054,134, 1088,132, 1128,112, 1158,116,
},.23,1,4)
cliff({
  -24,126, 14,118, 47,129, 67,140, 86,148, 91,162, 108,167, 121,165, 128,174,
  132,186, 157,195, 164,210,
},-.18,.6,9)
cliff({
  183,210, 192,184, 215,170, 251,153, 274,140, 291,139, 313,124, 332,127,
  345,136, 363,139, 393,152, 414,157, 448,174, 469,177, 491,187, 508,190,
  522,195, 540,199, 551,209,
},-.23,.9,9)
cliff({
  631,210, 643,201, 657,193, 671,191, 689,185, 720,178, 734,173, 749,173,
  763,168, 784,165, 803,152, 827,149, 852,139, 871,148, 892,151, 904,162,
  912,178, 928,181, 934,197, 959,210,
},.29,.8,8)
cliff({
  958,210, 972,200, 982,182, 1018,174, 1036,156, 1051,153, 1059,143, 1086,138,
  1101,127, 1146,111, 1167,105,
},.22,.47,10)

-- Two falls. White ribbons widen as they clear the lip and dissolve into
-- spray. The western torrent passes behind a nearer spur.
local function falls(x,y,width)
  for v=y,shore-1 do
    local h = v-y
    local run = h/(shore-y)
    local edge = round(x+4*math.exp(-h/3)-run*2)
    local w = round(width*(.82+.24*run)+.38*sin(.86*v))
    c:line(edge-1,v,edge+w+1,v,stone[7])
    for dx=0,w do
      local shine = 8.2+1.5*sin(2*dx+.23*sin(.85*v))+.65*sin(1.37*dx-.74*v)
      if dx==0 or dx==3 or h<2 then shine=10 end
      if run>.8 then shine=shine+(run-.8)*4 end
      c:px(edge+dx,v,tint(snow,shine))
    end
    if h>4 and h%9<=3 then c:px(edge-2,v,snow[8]) end
  end
  for i=-6,width+4 do
    local foam = 2+1.55*sin(i*.88)+.74*sin(i*1.76)
    local h = max(1,round(foam+2*(1-abs(i-width*.5)/width)))
    c:line(x+i-2,shore-1,x+i-2,shore-h,tint(snow,9+.68*sin(i*.63)))
  end
end
falls(163,148,13)
plane(stone[4],{608,194, 622,189, 636,188, 631,200, 635,205, 629,208, 619,206, 616,199, 611,202})
plane(stone[6],{604,193, 615,189, 621,189, 614,197, 613,206, 610,197, 606,202})
plane(stone[6],{634,187, 643,188, 639,193, 634,193, 631,201})
plane(stone[5],{627,189, 633,188, 630,194, 631,198, 628,203})
plane(stone[5],{613,193, 615,192, 611,201, 611,198})
plane(stone[7],{633,188, 638,187, 634,192, 631,197})
plane(snow[8],{636,187, 644,186, 636,189, 635,193, 634,191})
plane(snow[9],{602,192, 619,186, 636,185, 632,187, 621,188, 618,190})
falls(617,186,11)

-- Lateral headlands overlap the lower slopes. The seam between the walls
-- stays low at the centre, where it is visible under the suspended keel.
cliff({
  -22,116, 9,126, 28,130, 30,136, 49,142, 56,153, 71,160, 88,166, 96,182,
  99,191, 113,197, 116,209,
},-.14,.1,15)
cliff({
  197,210, 218,198, 226,183, 259,173, 274,174, 280,170, 303,164, 311,163,
  325,157, 341,157, 363,167, 368,166, 390,171, 400,177, 413,178, 422,192,
  439,199, 446,210,
},-.17,.04,13)
cliff({
  743,210, 751,203, 773,195, 780,184, 808,180, 818,168, 840,161, 860,157,
  885,169, 890,177, 905,181, 918,198, 930,210,
},.24,.2,10)
cliff({
  1023,210, 1031,194, 1047,188, 1060,173, 1087,168, 1094,163, 1111,160,
  1117,141, 1138,134, 1170,122,
},.26,.1,16)

-- Snow caught along the bedding planes, a few exposed fins of black slate
-- and strips of reflected sky on their left faces.
local function shelf(x,y,w,h,t,slant)
  local function planeAt(k,p)
    local pts = {}
    for i=1,#p,2 do
      local u,v=p[i]/40,p[i+1]/24
      local split=.028*sin(.31*p[i]+x)
      pts[i]=x+round(w*(u+split)+v*slant*.78)
      pts[i+1]=y+round(h*(v+split)+u*slant)
    end
    plane(k,pts)
  end
  planeAt(stone[t+1],{5,8, 24,3, 32,2, 39,1, 36,7, 32,9, 29,14, 25,11,
                       21,12, 16,21, 14,18, 8,23, 9,16, 5,18})
  planeAt(stone[t],{6,9, 14,6, 12,13, 9,15, 8,19, 9,11, 6,14})
  planeAt(stone[t+3],{4,9, 8,8, 6,15, 3,16, 1,23})
  planeAt(stone[t+2],{16,8, 22,6, 20,14, 17,17, 18,12, 14,13})
  planeAt(stone[t+3],{25,4, 27,7, 21,13, 23,7})
  planeAt(stone[t],{30,4, 34,4, 31,8, 28,12})
  planeAt(snow[8],{0,8, 13,5, 23,1, 33,1, 39,0, 37,2, 24,5, 19,8, 15,7, 11,9, 8,8})
  planeAt(snow[10],{2,8, 14,5, 22,2, 32,1, 29,3, 19,4, 12,7, 7,7})
end
for _,ledge in ipairs({
  {3,136,35,29,2,12}, {32,161,52,30,2,18}, {101,159,22,27,4,9},
  {213,171,29,21,4,2}, {271,188,22,18,2,-3}, {348,161,40,27,2,17},
  {407,175,24,18,4,5}, {441,184,30,16,3,11}, {491,189,29,13,4,8},
  {682,196,29,13,4,-3}, {708,189,18,16,4,1}, {772,181,24,17,3,3},
  {831,179,35,30,2,-5}, {877,164,29,26,3,9}, {981,140,35,29,3,5},
  {1060,187,29,20,3,-7}, {1090,145,28,21,3,4}, {1131,160,27,27,2,1},
}) do shelf(table.unpack(ledge)) end

-- Broken ice along the opposite shore. The glacier has calved in the
-- middle, leaving one pale shelf standing in front of the blue cirque.
local function hummock(x,y,w,h,near)
  local lean = .16*sin(x*1.76)
  local function paint(color,p)
    local pts = {}
    for i=1,#p,2 do
      local u,v=p[i]/33,p[i+1]/10
      pts[i]=x+round(w*(u+v*lean))
      pts[i+1]=y-round(h*v*(.9+.21*sin(x*.49+u*5)))
    end
    plane(color,pts)
  end
  paint(snow[near and 6 or 5],{0,0, 3,3, 8,4, 12,9, 17,10, 26,5, 28,5, 33,0})
  paint(snow[near and 8 or 7],{0,0, 2,3, 8,4, 12,9, 16,10, 14,4, 10,3, 8,1, 6,2})
  paint(snow[8],{20,3, 23,5, 28,4, 32,0, 26,2, 23,1})
  paint(snow[10],{0,0, 2,3, 8,4, 12,9, 17,10, 24,6, 28,5, 32,1,
    28,3, 23,3, 21,6, 18,7, 18,4, 15,8, 12,5, 11,6, 8,3, 4,3})
  dash(x-1,y,w+4,snow[9])
  dash(x+1,y,round(w*.6),snow[10])
end
for _,ice in ipairs({
  {-12,43,9}, {22,21,6}, {47,37,5}, {99,41,11}, {124,23,7}, {144,14,4}, {173,17,5},
  {190,36,7}, {203,38,10}, {232,25,4}, {263,13,5}, {301,38,8}, {334,21,4},
  {384,33,8}, {410,32,5}, {446,47,7}, {477,28,5}, {515,17,4}, {547,43,5},
  {569,37,5}, {582,24,7}, {596,17,4}, {636,19,4}, {645,32,7}, {684,17,4},
  {708,31,5}, {723,48,7}, {784,29,6}, {823,20,4}, {846,43,9}, {889,31,5},
  {921,41,8}, {952,25,6}, {981,20,4}, {1019,41,9}, {1064,26,6}, {1082,31,8},
  {1104,23,5}, {1121,34,8},
}) do hummock(ice[1],shore-1,ice[2],ice[3],false) end

-- Long, nearly level strokes of reflected sky. The actors cross this
-- entire band. Reserve the bright whites for foam and drifting floes.
for y=shore,H-1 do
  local h = y-shore
  local surface = 5.2-.038*h+.56*sin(.38*h)+2.25*math.exp(-h/5)
  local x=0
  while x<W do
    local n = round(5+3*sin(x*.69+y*.71)+sin(4.21*x+y*1.39))
    local wave = .59*sin(.046*x+1.23*y)+.45*sin(.71*y+.24*x)+.44*sin(1.37*x+.83*y)
    local inlet = .65*sin(.019*x+.08*h)+.49*sin(.13*h-.048*x)
    local gloss = 0
    for _,center in ipairs({169,sunX,622}) do
      local dist=abs(x-center+sin(2.46*y)*4)
      gloss=max(gloss,max(0,1-dist/(9+h*.25))*(1.9+1.57*sin(y*2.33)))
    end
    dash(x,y,n,tint(lake,surface+wave+inlet+gloss))
    x=x+n
  end
end
for i=0,133 do
  local x=round(i*8.83+4*sin(193*i))
  local y=shore+round(.71+.67*sin(i*137))
  local size=round(7+5*sin(37*i))
  dash(x,y,size,tint(lake,8.7+1.9*sin(17*i)))
end
-- Narrow light paths under the falls, small amber flecks under the sun.
for _,x in ipairs({169,sunX,622}) do
  for i=0,15 do
    local y = shore+round(2.69*i+.92*sin(12.32*i))
    local u = x+round((5+.67*i)*sin(i*4.52))
    local w = round(4+3*sin(.82*i))
    dash(u-2,y,w,x==sunX and halo[14] or tint(lake,9.3+.78*sin(.6*i)))
    if i%3==0 then dash(u-9,y,3,lake[9]) end
  end
end
for i=1,178 do
  local x = round((i*73+11*sin(23*i))%W)
  local y = shore+round((i*41+5*sin(43*i))%48)
  local n = round(5+3*sin(i*.27)+sin(i*3.89))
  dash(x,y,n,tint(lake,7.5+sin(.62*i)-.043*(y-shore)))
  if i%3==0 then dash(x+n+2,y,2,lake[7]) end
end
for _,floe in ipairs({
  {17,227,22,3}, {60,218,14,2}, {90,244,36,5}, {150,222,10,2}, {207,235,24,4},
  {241,217,27,3}, {302,248,14,2}, {388,228,23,3}, {451,219,11,2}, {483,242,22,3},
  {537,231,13,2}, {553,222,34,5}, {615,246,19,3}, {660,230,25,4}, {687,215,10,2},
  {703,238,11,2}, {764,224,29,3}, {827,248,40,5}, {885,219,17,2}, {920,236,23,3},
  {961,228,12,2}, {1006,219,17,3}, {1061,241,26,4}, {1119,222,19,3},
}) do
  local x,y,w,h=table.unpack(floe)
  dash(x+1,y+1,w,lake[4])
  dash(x-3,y+2,round(w*.81),lake[8])
  hummock(x,y,w,h,true)
  if w>20 then
    hummock(x+round(.52*w),y,round(.58*w),h-1,true)
    dash(x-5,y+1,3,snow[9])
  end
  dash(x+w+5,y,round(w*.17),lake[10])
end

return s

-- Tea seller at Veyra's upper hatch, facing right, 64 × 64.
-- A rose pinned to her cap matches the ones sewn on her apron.
-- The counter ends at (59,42) where the lift draws the rest of the cup.
-- Visual target: veyra-v3
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"ink","#21182f"},    {"boot","#43263a"},   {"hide","#894037"},
  {"chestnut","#a74b2c"},{"curl","#e9883a"},   {"smile","#8e3646"},
  {"milk","#fff1ce"},   {"pearl","#fffaf2"},  {"fold","#c7a8a0"},
  {"dusk","#7d5968"},   {"myrtle","#103d4e"}, {"spruce","#076960"},
  {"jade","#0a9c84"},   {"mint","#3cd7b5"},   {"dew","#8ff6c5"},
  {"wine","#83204b"},   {"rose","#ce305a"},   {"petal","#ff6984"},
  {"silk","#ffbec0"},   {"plum","#492337"},   {"umber","#80312c"},
  {"bronze","#a64c1d"}, {"copper","#d87522"}, {"amber","#f99b21"},
  {"gold","#ffbf2c"},   {"honey","#ffda57"},  {"wax","#fff396"},
  {"sun","#fffce3"},    {"white","#fffef8"},  {"china","#e7f2ff"},
  {"shadow","#aac1e2"}, {"blue","#5475b1"},   {"cobalt","#314cb6"},
  {"mist","#fff9e885"}, {"steam","#fffcf3dc"},
}) do palette[#palette+1]=colour end
local s = px.sprite{w=64,h=64,palette=palette}
local key = {
  i="ink", e="outline", b="boot", h="hide", H="hair", B="hair_d",
  C="chestnut", L="curl", c="skin_l", t="skin", r="skin_d", j="smile",
  F="pearl", m="milk", w="linen_l", a="fold", n="dusk",
  d="myrtle", v="spruce", g="jade", l="mint", f="dew",
  R="wine", p="rose", P="petal", S="silk",
  G="honey", y="amber", u="umber", o="copper", k="plum", W="wax",
}

-- The forward toe stays just clear of the cabinet. A ribbon and the
-- long apron tie follow the waist as she reaches across the brass.
local boots = {
  ".iwwai...iaani..",
  ".iwaai...iaani..",
  ".iwnni...ianni..",
  ".iyhbi...ihhbi..",
  ".ihhbi...ihbbi..",
  "ihhbbii..ihbbii.",
  "ihohhhi..ihhhbi.",
  "ibbibbi..ibbibi.",
  "iiiiiii..iiiiii.",
}
local skirt = {
  "......iiiiiiiiii.....",
  ".....ilggvvvvvddi....",
  ".....iggvvvdddddi....",
  "....ilggvdgggggvi....",
  "....ilggvdlgllggi....",
  "...ilggvvdlgflggvi...",
  "...iggvvvdglfllgvi...",
  "...igvgvvdglglggvi...",
  "..ilgvgvvvggvgvggvi..",
  "..igvlgvvdglvlvgvvi..",
  "..igvlgvvdglvlvgvvi..",
  ".ilgvggvvdggvlvvvdi..",
  ".igvvggvvdggggvvvdi..",
  ".igvvggvvdglggvgvvi..",
  "iggvvggvvvwwmmwwaai..",
  "igvvvggvvdvvananndi..",
  "igvvvggvvvdddddddi...",
  "ilgggggvvvvvvvvddi...",
  ".iiiiiiiiiiiiiiii....",
}
local bow = {
  "..iii..iii.",
  ".iSPPiippRi",
  ".iPppPPpii.",
  "..iiRppi...",
  "..iPpiRi...",
  ".iPpiiRi...",
  "iPpi.ipi...",
  ".ii..ii....",
}
local top = {
  ".....iiiiii..",
  "....imwctrai.",
  "...iFmFmwmmi.",
  "..immmgmwwnai",
  "..imwwlgagggi",
  "..iaaaglggvvi",
  "..invvggvgvi.",
  "...ivdgvgvvi.",
  "...ivdvgvvi..",
  "...iSPpppRyi.",
  "...ipppRRRoi.",
  "....iiiiiii..",
}

local function clothes(c,dx,dy,tie)
  c:grid(26,55,boots,key)
  c:grid(22,36,skirt,key)
  -- Three embroidered roses and a row of scallops.
  c:grid(31,40,{
    "....S...",
    "...PGP.d",
    "....pvl.",
    ".l..v...",
    "..v...l.",
    ".SP.vv..",
    "SPyp.P..",
    ".pR.PGP.",
    "..v..p..",
    "....v...",
  },key)
  for j,row in ipairs(top) do
    local offset=math.floor(dx*math.max(0,11-j)/10+.5)
    c:grid(28+offset,26+j+dy,{row},key)
  end
  for j,row in ipairs(bow) do
    c:grid(22+(j>4 and tie or 0),34+j,{row},key)
  end
end

-- Rouged cheek, little upturned smile and a curl in front of one ear.
local smile = {
  "..iiiii..",
  ".iLCCCHi.",
  "iLCCBHHi.",
  "iCHHcccti",
  "iHBtcteci",
  "iBrtPtctti",
  ".iGtrjcji",
  ".iBirtjti",
  "..i.trii.",
  "....tti..",
}
local down = {
  "..iiii...",
  ".iLCCCHi.",
  "iLCCCCHHi",
  "iCHHBHcti",
  "iHBtcBcti",
  "iBrtPteci",
  ".iGtrcctti",
  ".iBirjtci",
  "..i.trii.",
  "....tti..",
}
local cap = {
  "...iiiiii....",
  ".iiFFFmmwii..",
  "iFFmmwmmwwwi.",
  "iFmwwaawmaaii",
  ".iwmmFFFFmmmi",
  ".iaaiiiiiiii.",
  "..ii.........",
}
local function head(c,x,y,look)
  c:grid(x-5,y+1,{
    "..iiii..",
    ".iLCHHi.",
    "iLCHHBBi",
    "iCHBBHHi",
    ".iBBHBBi",
    "..iBBBi.",
    "...iii..",
  },key)
  c:grid(x,y,look and down or smile,key)
  c:grid(x-3,y-3,cap,key)
  c:grid(x-5,y-1,{
    "..ii...",
    ".iPPi.i",
    "iSyPigi",
    "ipPRlvi",
    ".iRiii.",
  },key)
end

-- Lacquered cabinet with a gilt lozenge to match the lower counter.
local function counter(c)
  c:grid(40,42,{
    "iiiiiiiiiiiiiiiiiiii",
    "iWWWWGGGGyyGGWWGGyoi",
    "iyyooyyoooooyyyoooui",
    ".iuuuukkkkkkkkkkkki.",
    "..ikkkkkkkkkkkkkki..",
    "..iohhhhhhhhhhhuui..",
    "..ihkkkkkykkkkkhui..",
    "..ihkuuuyyyuuukhui..",
    "..ihkuuyyGyouukhui..",
    "..ihkuyGGGyyoukhui..",
    "..ihkuoyyyyouukhui..",
    "..ihkuuoyyouuukhui..",
    "..ihkkkkookkkkkhui..",
    "..iohhhhhhhhhhhuui..",
    "..iukkkkkkkkkkkkki..",
    ".ioooyyyoooooooooui.",
    ".iuhhhhhhhhhhhhuuki.",
    ".iiiiiiiiiiiiiiiiii.",
    "..iohhi........ihui.",
    "..ihkki........iuki.",
    "..ikkki........ikki.",
    "..iiiii........iiii.",
  },key)
  c:fill(42,43,4,1,"sun")
  c:px(49,50,"wax")
end

-- Rolled linen above bare forearms. Keep the brightest line on the
-- upper-left side of the sleeve when the elbow turns for the wave.
local function stroke(c,x,y,u,v,colours)
  local vertical=math.abs(v-y)>math.abs(u-x)
  for n,tone in ipairs(colours) do
    local offset=n-2
    local dx,dy=vertical and offset or 0,vertical and 0 or offset
    c:line(x+dx,y+dy,u+dx,v+dy,tone)
  end
end
local shoulder={"milk","linen_l","fold","dusk"}
local sleeve={"pearl","milk","linen_l","fold"}
local farSkin={"skin","skin","skin_d"}
local nearSkin={"skin_l","skin","skin_d"}
local function arm(c,near,x,y,elbowX,elbowY,wristX,wristY,gesture)
  stroke(c,x,y,elbowX,elbowY,near and sleeve or shoulder)
  c:grid(x-2,y-2,near and {
    ".FFmm.","FFmmmw","Fmmmww","mmmwwa",".wwaa.",
  } or {
    ".mmw.","mmwww","mwwaa",".waa.",
  },key)
  stroke(c,elbowX,elbowY,wristX,wristY,near and nearSkin or farSkin)
  if elbowX-x>5 then
    c:grid(elbowX-3,elbowY-2,{".Fm",".mw","mw","wa","an"},key)
  else
    c:grid(elbowX-2,elbowY-2,{"Fmmw","mwwa"},key)
  end
  if gesture=="wave" then
    c:grid(wristX-1,wristY-5,{
      ".c.c.",".c.ct","cctt.",".ttr.",".tr..",
    },key)
  elseif gesture=="turn" then
    c:grid(wristX,wristY-4,{"..c.",".cct","ccct",".tt.","tr.."},key)
  elseif gesture=="hold" then
    c:grid(wristX,wristY-2,{".ctt","cct.","tttr",".rr."},key)
  elseif gesture=="slide" then
    c:grid(wristX,wristY-2,{"..c.",".ct.","ccct","ttrr"},key)
  else
    c:grid(wristX,wristY-1,{".cct","ccttt",".rr."},key)
  end
  if near then
    c:grid(wristX-2,wristY-1,{"G","y","u"},key)
  elseif gesture=="wave" or gesture=="turn" then
    c:grid(wristX-1,wristY,{"Gyo"},key)
  end
  c:outline("ink")
  c:fill(60,0,4,64,nil)
end

-- The far hand takes the old handle. On the way down it waves the rider
-- along while the other hand stays by the fresh saucer.
local far = {
  [12]={41,38,45,34,"turn"},
  [13]={44,37,48,32,"turn"},
  [14]={46,36,52,32,"hold"},
  [15]={48,36,56,35,"hold"},
  [16]={48,37,53,35,"hold"},
  [17]={45,38,48,35,"hold"},
  [18]={36,39,37,39,"hold"},
  [19]={39,40,42,44,"hold"},
  [26]={42,37,45,34,"turn"},
  [27]={45,35,48,30,"turn"},
  [28]={45,30,49,25,"wave"},
  [29]={45,28,51,23,"wave"},
  [30]={45,28,52,23,"turn"},
  [31]={45,28,49,23,"wave"},
  [32]={45,28,47,23,"wave"},
  [33]={45,28,51,23,"turn"},
  [34]={45,30,50,25,"wave"},
  [35]={45,35,48,31,"turn"},
  [36]={43,37,45,35,"hold"},
}
local rest={40,38,44,40,"hold"}
local wipe={40,41,42,43,44,44,43,42,41,40,40,40}
-- Shoulder travel, head tilt, elbow and wrist. One row per tray pose
-- from the first reach until the tea cools enough to carry inside.
local moves = {
  [12]={0,0, 0,  31,38,39,39,"hold"},
  [13]={1,0, 0,  31,38,38,39,"hold"},
  [14]={2,0, 0,  32,38,38,40,"hold"},
  [15]={3,1, 1,  33,39,38,41,"hold"},
  [16]={4,1, 1,  34,40,38,42,"hold"},
  [17]={3,1, 1,  34,40,39,43,"hold"},
  [18]={2,1, 1,  35,40,41,43,"hold"},
  [19]={4,1, 1,  43,39,49,40,"slide"},
  [20]={5,1, 0,  47,38,56,40,"slide"},
  [21]={5,1, 0,  47,38,56,40,"slide"},
  [22]={4,1, 0,  46,38,56,40,"slide"},
  [23]={4,1, 1,  46,38,55,40,"slide"},
  [24]={2,1, 1,  39,39,48,40,"slide"},
  [25]={0,1, 1,  30,39,36,40,"slide"},
  [26]={0,0, 1,  30,39,36,40,"slide"},
  [27]={-1,0,0,  30,39,36,40,"slide"},
  [34]={0,0, 0,  30,39,36,40,"slide"},
  [35]={0,0, 1,  30,39,36,39,"slide"},
  [36]={0,1, 1,  30,39,36,40,"slide"},
  [37]={0,1, 1,  31,39,37,42,"slide"},
  [38]={0,1, 1,  31,39,38,43,"hold"},
  [39]={0,1, 1,  31,39,38,42,"hold"},
  [40]={0,0, 1,  31,39,39,40,"hold"},
}
for f=28,33 do moves[f]=moves[27] end

-- Continue the exact porcelain and gilding from veyra-tray/tray.lua.
-- This cel stops at x59 even while the two halves share a saucer.
local china = {
  i="ink", b="plum", u="umber", c="bronze", o="copper", a="amber",
  g="gold", h="honey", w="wax", f="sun", m="white", p="china",
  l="shadow", k="blue", B="cobalt",
}
local chipped = {
  "......iiiii..iiiii.",
  "..iiiiwhfffiihhhgai",
  ".ifwhgimmmmubmmpli.",
  "iwhibiimmmcmmmplki.",
  "ighb..immmommmplki.",
  "iagii..immuomplki..",
  ".ioghghiimmpplki...",
  "..iibbbiibbbbi.....",
}
local fresh = {
  ".iiiiiiiiiiii......",
  "ihffhggggghgaiiiii.",
  ".immmmmmmmpliwhgai.",
  ".immmBBmmplibii.hoi",
  ".immBggBmpli...igoi",
  "..impBBmplki..ihoci",
  "...ilmpplkiihhgoci.",
  "....ibbbiibbbiii...",
}
local saucer = {
  "....ihwwgoi.....",
  "ifmmmppppppplkki",
  ".iiiillkkklliii.",
}

-- The first curl crosses the seam on frame 24. It thins as she takes
-- the cup below the counter, leaving the returning trolley empty.
local function curl(c,x,y,f)
  local phase=(f-19)/8
  local h=math.min(10,6+(f-19)*2,(39-f)*2)
  if f>=26 and f<=35 then
    h=math.min(h,5+2*math.max(0,28-f,f-33))
  end
  for j=0,h-1 do
    local offset=1.6*math.sin(phase*math.pi*2+0.65*j)
    local u=x+7+offset+j*.57
    c:px(u+1,y-1-j,"mist")
    c:px(u,y-1-j,j<h-2 and "steam" or "mist")
    if j>1 and j<h-3 then c:px(u-1,y-1-j,"mist") end
    if j<6 then c:px(x+11+offset*.5+j*.48,y-1-j,j<4 and "steam" or "mist") end
  end
end
local cups = {
  [16]={56,31}, [17]={51,31}, [18]={40,35},
  [19]={53,31}, [23]={59,31}, [24]={52,31},
  [35]={40,30}, [36]={40,31}, [37]={41,34}, [38]={41,38},
}
local function service(c,f)
  local p=cups[f]
  if f>=25 and f<=34 then p={40,31} end
  if not p then return end
  local x,y=p[1],p[2]
  local hot=f>=19
  c:grid(x,y,hot and fresh or chipped,china)
  c:grid(hot and x or x+4,y+8,saucer,china)
  if hot then curl(c,x,y,f) end
  c:fill(60,0,4,64,nil)
  c:fill(0,42,60,22,nil)
end

local function seller(f,dx,dy,look,ex,ey,wx,wy,hand)
  arm(s:cel("far arm",f+1),false,37+dx,31+dy,table.unpack(far[f] or rest))
  local lag=(f>=15 and f<=17 or f>=20 and f<=22) and -1 or 0
  clothes(s:cel("dress",f+1),dx,dy,lag)
  head(s:cel("profile",f+1),33+dx,21+dy,look==1)
  arm(s:cel("near arm",f+1),true,33+dx,31+dy,ex,ey,wx,wy,hand)
  service(s:cel("china",f+1),f)
  counter(s:cel("counter",f+1))
  if hand=="wipe" then
    s:cel("polishing cloth",f+1):grid(wx-1,40,{
      ".imwwwaai.",
      "imFmmmwaii",
      "iiiiiiiii.",
    },key)
  end
end
for f=0,41 do
  if moves[f] then
    seller(f,table.unpack(moves[f]))
  else
    local wrist=wipe[f+1] or wipe[1]
    local reach=wrist-40
    seller(f,reach//3,0,(f>=3 and f<=7) and 1 or 0,
           32+reach,39,wrist,39,"wipe")
  end
end
s:duration(100)
s:tag("Server",1,42)
return s

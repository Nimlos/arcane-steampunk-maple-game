-- Veyra fruit porter. Left-facing, 64 x 64. Hot brass and scarlet against
-- the falls. Push against the cart at (6,38), walk on the edge at y64.
local palette = {table.unpack((require('palette')))}
for _, colour in ipairs({
  {'ink','#21182f'}, {'boot','#43263a'}, {'hide','#894037'},
  {'saddle','#b35b2d'}, {'rim','#eb9842'}, {'sun','#ffdd8a'},
  {'milk','#fff1ce'}, {'white','#fffaf2'}, {'fold','#bbb0bb'},
  {'seam','#796176'}, {'indigo','#242353'}, {'deep','#273b75'},
  {'blue','#2757a0'}, {'sky','#3785ce'}, {'lapis','#67b4e2'},
  {'ruby','#ed3040'}, {'blood','#a40f30'}, {'wine','#560e2c'},
  {'ember','#ff7948'}, {'cloth','#604555'}, {'twill','#926462'},
  {'crease','#412d42'}, {'nut','#6c302e'},
}) do palette[#palette+1] = colour end
local s = px.sprite{w=64, h=64, palette=palette}
local key = {
  i='ink', e='outline', B='hair_d', H='hair', C='hair_l',
  k='boot', n='nut', h='hide', l='saddle', g='rim', G='sun',
  p='indigo', d='deep', b='blue', v='sky', V='lapis',
  c='skin_l', s='skin', r='skin_d', F='white', m='milk',
  w='linen_l', t='fold', a='seam', R='ruby', u='blood',
  j='wine', E='ember',
}

-- Boot drawings register on the ankle. Keep the same point on the
-- ball of the foot planted through the last three rolls of the sole.
local flat = {-4,0,{
  '...lhk',
  '.glhhk',
  'hhhkkk',
}}
local brace = {-5,0,{
  '...llhk',
  '.gglhhk',
  'llhhkkk',
}}
local peel = {-4,0,{
  '...lhk',
  '..glhk',
  'glhhkk',
  'hhkk',
}}
local rise = {-4,0,{
  '...lhk',
  '...lhk',
  '..lhkk',
  'glhkk',
  'hkk',
}}
local point = {-4,0,{
  '...lhk',
  '...lhk',
  '..lhkk',
  '.glhk',
  'glhk',
  'hkk',
}}
local hang = {-1,-1,{
  'lhk',
  'lhkk',
  'lhkk',
  '.lhk',
  '.glhk',
  '.glhk',
  '..hk',
}}
local swing = {-2,0,{
  '.lhk',
  '.lhk',
  '.lhk',
  '.ghk',
  'glhk',
  'lhk',
}}
local reach = {-4,-1,{
  '...lhk',
  '.glhhk',
  'lhhhkk',
  '.kkkkk',
}}

-- Ankle, knee, hip and roll. The far boot follows eight poses later.
-- At 75 px/s the street moves 3.75 native pixels under each pose.
-- Match the scene rounding on the two negative half-pixel offsets.
local gait = {
  {25,60, 24,48, 35,42, flat},   {29,60, 25,49, 35,43, flat},
  {32,60, 26,51, 35,43, flat},   {36,60, 29,51, 36,42, flat},
  {40,60, 32,52, 36,41, flat},   {44,60, 36,52, 36,40, flat},
  {47,59, 39,52, 37,40, peel},   {51,58, 42,51, 37,41, rise},
  {55,57, 46,50, 37,42, point},  {57,54, 46,51, 37,43, swing},
  {55,51, 44,53, 37,43, hang},   {50,50, 39,54, 36,42, hang},
  {44,52, 33,52, 36,41, swing},  {37,54, 27,48, 36,40, rise},
  {30,57, 25,47, 35,40, flat},   {26,59, 24,47, 35,41, reach},
}
local shaded = {g='rim',l='saddle',h='boot',k='crease'}

-- Across each length of cloth, put the lit seam on the day side and
-- gather width above the knee. The boot cuff turns with the shin.
local function leg(c, near, pose)
  local ax,ay,kx,ky,hx,hy,roll = table.unpack(pose)
  local light = near and 'twill' or 'cloth'
  local mid = near and 'cloth' or 'crease'
  local dark = near and 'crease' or 'pants_d'
  local leather = near and key or shaded
  local function cut(x,y,u,v,paint)
    local dx,dy = u-x,v-y
    local len = math.sqrt(dx*dx+dy*dy)
    for j=math.min(y,v)-3,math.max(y,v)+3 do
      for i=math.min(x,u)-3,math.max(x,u)+3 do
        local t = ((i-x)*dx+(j-y)*dy)/len
        local side = ((i-x)*dy-(j-y)*dx)/len
        local along = math.max(0,math.min(len,t))
        local width,colour = paint(along/len, side)
        if side*side+(t-along)^2 <= width*width then c:px(i,j,colour) end
      end
    end
  end
  cut(kx,ky,ax,ay,function(t,b)
    local side = ax-kx>=ay-ky and b or -b
    if t<0.33 then return 1.86, side>0.94 and light or side<0 and dark or mid end
    if t<0.42 then return 1.86, 'ink' end
    if t<0.52 then return 1.92, side>0 and leather.g or leather.l end
    if t<0.61 then return 1.67, leather.k end
    return 1.44, side>0.7 and leather.l or side<0 and leather.k or leather.h
  end)
  cut(hx,hy,kx,ky,function(t,b)
    local colour = b<-1.15 and t<0.88 and light or b>0.4 and dark or mid
    if t>0.74 and b>0 then colour=dark end
    return 2.65-0.73*t, colour
  end)
  c:grid(ax+roll[1],ay+roll[2],roll[3],leather)
  c:outline('ink')
end

-- The collar sits under the chin. A low crown and short curved peak let
-- the porter watch the deck through the push.
local profile = {
  '...iiiiii.',
  '..iHHHBBBi',
  '..iHcCHBBi',
  '.icsccHHBi',
  '.iceccsHBi',
  'iccssrcsBi',
  '.irrssrBi.',
  '.icssrrsi.',
  '..iiirsri.',
  '.....isi..',
}
local cap = {
  '.....iiiii...',
  '...iiVVVvvi..',
  '..iGVvvvbbdi.',
  '..igvvbbbddi.',
  '.iGGgddddppi.',
  'ivbbiiiiiipi.',
  '.iii......i..',
}

-- The back tilts away from the handle. Short waistcoat over the hip,
-- with the slant of the belt picked up again in the pouch flap.
local vest = {
  '....llll',
  '...lggglll',
  '..mllggglll',
  '.mwwllgggllll',
  '.mmwwlllllllhh',
  'wwwwallllllllhh',
  'wwtttahllllllhhh',
  '.ttaaaahhlllhhhhn',
  '..taannnhhhhhhhhn',
  '....innnnhhhhhnnn',
  '.....iknnnnnnnnnkk',
  '......ikkknnnnkkkk',
  '.......ikkkkkkkkkk',
  '.........kkkknnnnn',
  '..........nhhhnnnn',
  '...........nnnnnnn',
}
local belt = {
  '........iii...',
  '.......igkki..',
  '......ighkki..',
  '.....ihkkihii.',
  '....ihkkiiglli',
  '...ihkkilgggli',
  '..iGGkilllGhhi',
  '.ihGgikhhgllhi',
  'ihkkikklllhhi.',
  'ikki.ikhhhhi..',
  '.ii...iiiki...',
  '.........i....',
}
local scarf = {
  '......iii.',
  '....iiERui',
  '...iERRRji',
  '..iERujji.',
  '.iRRuji...',
  'iRuuji....',
  'iuji......',
  '.ii.......',
}

-- The breeze lifts the two ends of the scarf. Let the wave travel
-- from the knot outwards and pull the cloth taut as the cart rolls.
local function ribbon(c,f,y,upper,ready)
  local length = upper and 23 or 31
  local tip = upper and -9 or -2
  if ready then
    length = length-3
    tip = upper and -3 or 6
  end
  local drift = (upper and 26 or 27) + tip - (ready and 1 or 0)
  for x=0,length do
    local t = x/length
    local phase = (upper and 0.1 or 0.41) + t*1.23 - f/16
    local wave = math.sin(phase*2*math.pi)
    local rise = y + (drift-y)*t + wave*t*(ready and 1.55 or 2.3)
    if not upper then rise = rise - math.sin(3*t*math.pi) end
    local top = math.floor(rise+0.5)
    local tail = x>length-4
    local u = 22+x
    if not tail then
      c:px(u,top-1,wave<-0.35 and 'ember' or 'ruby')
    end
    c:px(u,top,'ruby')
    if x<length then c:px(u,top+1,'blood') end
  end
end

-- One elbow shows over the other. The near roll is lit along its fold.
local behind = {
  '............ttt',
  '..........wttaa',
  '.........wttaa',
  '........ttaaa',
  '......wttaaa',
  '....srtaaa',
  '..rsrrra',
  'rhhrrr',
}
local farGlove = {
  '...llk',
  '.lhhkk',
  'hhkkk',
  'kk',
}
local sleeve = {
  '........FFmm',
  '......mFFmmwt',
  '.....mFFmmwtt',
  '....mFmmmwtt',
  '...ttmmwttt',
  '..mFamwww',
  '.mFmwatw',
  '..mwwta',
  '...tta',
}
-- When his weight drops, he gives at the elbows while the palms stay
-- on the grip. Each draw ends against the inside of the rolled cuff.
local forearm = {
  {'......ccs',
   '.....ccssr',
   '...cccssrr',
   '..ccsssrr',
   '.csssrr',
   'srrr'},
  {'.......cs',
   '......ccsr',
   '....cccssr',
   '..cccssrrrr',
   '.ccssrrr',
   'srrr'},
  {'.......cs',
   '......ccsr',
   '....cccssr',
   '..cccsssrrr',
   '.cccssrrrr',
   'ssrrr'},
}
local gloves = {
  '.....ii..',
  '..iiighki',
  '.igglhlki',
  'ilhhlhki',
  'ihkkihi',
  '.ihhii',
  '..ii',
}

-- Idle has a lower rear heel and a higher shoulder. The knee flexes
-- under the load while the cuffs rise and fall with the chest.
local readyNear = {25,60, 25,48, 34,41, flat}
local lean = {25,60, 24,48, 34,41, flat}
local readyFar = {48,60, 41,51, 36,41, brace}
local weight = {0,1,1,0,-1,-2,-2,-1}
local chest = {0,1,1,1,0,-1,-1,-1}
local head = {-1,0,1,1,1,0,-1,-1}
for f=0,31 do
  local t = f%8+1
  local hip,dy,look = weight[t],chest[t],head[t]
  local near,back = gait[f%16+1],gait[(f+8)%16+1]
  local ready = f>=16
  if ready then
    near = (f>=18 and f<=25) and lean or readyNear
    back = readyFar
    hip = -1
    dy = (f>=20 and f<=26) and -2 or -1
    look = (f>=22 and f<=27) and -3 or -2
  end
  local function cel(name) return s:cel(name,f+1) end
  local function part(name, x, y, rows)
    local c = cel(name)
    c:grid(x,y,rows,key)
    return c
  end
  local tails = cel('tails')
  ribbon(tails,f,26+dy,true,ready)
  ribbon(tails,f,27+dy,false,ready)
  tails:outline('ink')
  local far = part('far arm',4,29+dy,behind)
  far:grid(3,34,farGlove,key)
  far:outline('ink')
  leg(cel('far leg'),false,back)
  leg(cel('near leg'),true,near)
  part('waistcoat',18,27+dy,vest):outline('ink')
  part('belt',ready and 26 or 27,34+hip,belt)
  part('head',13,21+look,profile)
  part('cap',10,18+look,cap)
  part('knot',17,24+dy,scarf)
  local elbow = math.max(-1,dy)
  local arm = part('near arm',8,33+elbow,forearm[elbow+2])
  arm:grid(13,29+dy,sleeve,key)
  arm:outline('ink')
  part('grip',3,35,gloves)
end
s:duration(50)
s:tag('Porter',1,32)
return s

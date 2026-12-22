-- Central Station mechanic. 48x64 right-facing study, floor (24,64).
-- The lift wheel is centred on (44,27). The bent knee lowers the eye two rows.
local palette = {table.unpack((require('palette')))}
for _, colour in ipairs({
  {'ink','#21182f'}, {'boot','#43263a'}, {'hide','#874039'},
  {'red','#c35b39'}, {'copper','#f39248'}, {'sun','#ffdd8a'},
  {'milk','#fff1ce'}, {'shade','#a76c63'}, {'sail','#fcd598'},
}) do palette[#palette+1] = colour end
local s = px.sprite{w=48, h=64, palette=palette}
local key = {
  i='ink', e='outline', b='boot', h='hide', l='leather_l',
  R='red', C='copper', H='hair', m='milk', w='linen_l', a='shade',
  f='sail', G='sun', g='brass', c='skin_l', s='skin', r='skin_d',
  S='iron_l', j='iron', T='rune_l', t='rune',
}

local apron = {
  '.......iiiii.',
  '......imwwai.',
  '.....imwwhRhi',
  '....imwwhRRhi',
  '....iwwhRRhi.',
  '...ifwhRRRhi.',
  '...iahRRRhi..',
  '..iaRRRRRhi..',
  '..ihRRRRRhi..',
  '..iihRRRhhi..',
  '.ilhiiihhhi..',
  '.ihhhhhiGGi..',
  '.iiibbbiggi..',
  '.iRRhiibbhi..',
  '.iCRRRRhhhi..',
  '.iRRRRRhhhi..',
  '..iRRRRRhhi..',
  '..ihhhhRRhhi.',
  '...iiiihhhhi.',
  '.......iiii..',
}
local spanner = {
  '...i.i.',
  '..iSiSi',
  '..imSji',
  '...iSi.',
  '..ilgi.',
  '..ihbi.',
  '..iSi..',
  '.iSi...',
  '.iji...',
  '..i....',
}
local head = {
  '....iiiii...',
  '..iihRHHHi..',
  '.iCRHHbbHHi.',
  '..iHbbHirci.',
  '.iHHibcssei.',
  'iHHiirrscssi',
  '.ii.iHirssi.',
  '....iirsii..',
  '.....irri...',
}
local goggles = {
  '...iiiii.',
  '.iihgGggi',
  'iRRgTtigi',
  '.ihiggiii',
  '..iiiii..',
}
local nearSleeve = {
  '..iii..',
  '.imwwi.',
  'imwwwi.',
  'iwwwwai',
  '.iwwami',
  '.iawmwa',
  '..imwac',
  '...iars',
  '....irr',
  '.....ii',
}
local nearGlove = {
  '.iii.',
  'iGlli',
  'ilhhi',
  'Glhli',
  'ghbi.',
  'si...',
  'i....',
}
local farSleeve = {
  'iiii...',
  'iaaai..',
  'iawaai.',
  '.iwaari',
  '..iarss',
  '...irrs',
  '....irr',
  '.....ii',
}
local farGlove = {
  '.ii..',
  'gGli.',
  'glhli',
  'bhhbi',
  'ibbi.',
  '.ii..',
}

-- The upper hand lets go first. Leave the thumb hooked until the fingers
-- clear the rim, then catch the next spoke before moving the lower hand.
local nearOpen = {
  '.iii.',
  'iGlli',
  'ilbii',
  'Gli..',
  'glii.',
  'shhi.',
  'iii..',
}
local farOpen = {
  '.iii.',
  'gGlli',
  'glbii',
  'bhi..',
  'ihii.',
  '.ii..',
}
local lookingUp = {
  '....iiiii...',
  '..iihRHHHi..',
  '.iCRHHbbHHi.',
  '..iHbbHicei.',
  '.iHHibcsccsi',
  'iHHiirrsssi.',
  '.ii.iHirsi..',
  '....iirsii..',
  '.....irri...',
}

local swept = {
  [3]='iiCR', [4]='iRHH', [5]='.iHH', [6]='..iH', [7]='..i.',
}
local elbow = {[17]=-1,[18]=-2,[19]=-3,[20]=-3,[21]=-2,[22]=-1}

local pose = require('arcane.pose')
local function round(x) return math.floor(x+0.5) end

-- Zero-based frames shared with the wheel. Both grips turn through
-- 5, 13, 23, 34, 41 and 45 degrees from the left and lower-left spokes.
-- Each row gives the centres of the near glove and the far glove.
local grips = {
  [0]={34,27,36,35},
  [10]={34,28,37,35}, [11]={34,29,38,36}, [12]={34,31,40,37},
  [13]={35,33,42,38}, [14]={36,34,43,38}, [15]={37,34,44,38},
  [18]={34,34,44,38}, [19]={32,32,44,38}, [20]={32,29,44,38},
  [21]={34,27,44,38}, [22]={34,27,42,39}, [23]={34,27,39,39},
  [24]={34,27,36,37}, [25]={34,27,36,35},
}

-- Brace on the front boot, drive the hips back, then roll the far
-- shoulder forward to keep the second hand on the underside of the wheel.
-- Hip x, knee compression, shoulder x, reach of the far elbow.
local weight = {
  [0]={0,0,0,0},
  [5]={0,-1,0,0}, [7]={1,-1,1,0}, [9]={1,0,1,0},
  [10]={0,0,0,0}, [11]={-1,1,0,0}, [12]={-1,2,0,1},
  [13]={-1,3,1,1}, [14]={-1,4,1,2}, [15]={0,4,2,2},
  [17]={1,3,2,2}, [19]={1,2,2,2}, [21]={1,1,2,2},
  [22]={1,1,1,2}, [23]={1,0,1,1}, [24]={0,0,0,0},
}

local function previous(keys,t)
  while not keys[t] do t=t-1 end
  return table.unpack(keys[t])
end

local function arms(f,t,sx,dy,reach,far)
  local x,y,u,v = previous(grips,t)
  local ex,ey = 31+sx+reach,34+dy
  far:grid(ex-6,ey-5,farSleeve,key)
  for col=ex+1,u-3 do
    local mid = ey+round((v-ey)*(col-ex)/(u-2-ex))
    local wrist = col == u-3 and v == ey+1 and u == ex+5
    far:grid(col,mid-1,wrist and {'i','r','i'} or {'i','s','r','i'},key)
  end
  far:grid(u-2,v-2,t>=22 and t<=24 and farOpen or farGlove,key)

  -- Fold the near elbow towards the buckle while the hand is free.
  local near = s:cel('rolled sleeve and upper grip',f)
  local loose = t>=18 and t<=20
  local fold = elbow[t] or 0
  for i,row in ipairs(nearSleeve) do
    near:grid(21+sx+round(fold*(i-1)/9),26+dy+i,{row},key)
  end
  ex,ey = 27+sx+fold,34+dy
  for col=ex+1,x-3 do
    local mid = ey+round((y+2-ey)*(col-ex)/(x-2-ex))
    near:grid(col,mid-2,{'i','c','s','s','i'},key)
  end
  near:grid(x-2,y-2,loose and nearOpen or nearGlove,key)
end

for frame=0,59 do
  local f = frame+1
  local t = frame>=25 and frame<=43 and frame-18 or frame
  local hip,dy,sx,reach = previous(weight,t)
  local watch = frame>=36 and frame<=51
  if frame>=44 then
    hip,dy,sx,reach = 0,0,0,0
    if frame<=50 then hip,dy,sx = -1,-1,-2
    elseif frame<=52 then sx = -1 end
  end

  local legs = s:cel('brace',f)
  local knee = round(dy/2)
  pose.leg(legs,false,23+hip,39+dy,{28,60,30+knee,49+knee,'flat'},64)
  pose.leg(legs,true,21+hip,39+dy,{13,58,18+knee+hip,49+knee,'push'},64)
  local far = s:cel('lower grip',f) -- Behind the apron.

  local coat = s:cel('oilskin apron',f)
  local hem = (t>=11 and t<=14) and 1 or (t>=16 and t<=19) and -1 or 0
  local left
  for i,row in ipairs(apron) do
    local offset = hip+round((sx-hip)*math.max(0,11-i)/10)
    if i>=17 then offset=offset+hem end
    local edge = 15+offset+row:find('i')
    if left and left>edge+1 then coat:line(edge+1,24+dy+i,left,24+dy+i,'ink') end
    left = edge
    coat:grid(16+offset,25+dy+i,{row},key)
  end
  s:cel('spanner in belt loop',f):grid(14+hip,34+dy,spanner,key)

  local face = s:cel('windblown hair and jaw',f)
  local hx,hy = 19+sx,18+dy
  if t>=18 and t<=21 then hx=hx-1 end
  if t==20 or t==21 then hy=hy-1 end
  local gust = (t>=12 and t<=15) or (frame>=36 and frame<=38)
  for i,row in ipairs(watch and lookingUp or head) do
    if gust and swept[i] then row=swept[i]..row:sub(5) end
    face:grid(hx,hy+i-1,{row},key)
  end
  if frame==3 or frame==34 or frame==35 or frame==52 then
    face:line(hx+8,hy+4,hx+9,hy+4,'shade')
  end
  s:cel('goggles pushed back',f):grid(hx+3,hy-(watch and 3 or 2),goggles,key)
  arms(f,t,sx,dy,reach,far)
  s:duration(f,100)
end
s:tag('Crank',1,60)
return s

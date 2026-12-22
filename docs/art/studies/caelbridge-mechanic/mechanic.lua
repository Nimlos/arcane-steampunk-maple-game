-- Central Station mechanic. 48x64 right-facing study, floor (24,64).
-- The lift wheel is centred on (44,27). The bent knee lowers the eye two rows.
local palette = require('palette')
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
local function part(name, x, y, rows)
  s:layer(name):grid(x,y,rows,key)
end

local pose = require('arcane.pose')
local legs = s:layer('brace')
pose.leg(legs, false, 23,39, {28,60,30,49,'flat'},64)
pose.leg(legs, true,  21,39, {13,58,18,49,'push'},64)

part('lower grip',25,29,{
  'iiii..........',
  'iaaai.........',
  'iawaai........',
  '.iwaari.......',
  '..iarssi..ii..',
  '...irrssigGli.',
  '....irrrrglhli',
  '.....iiiibhhbi',
  '.........ibbi.',
  '..........ii..',
})

part('oilskin apron',16,26,{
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
})

part('spanner in belt loop',14,34,{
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
})

part('windblown hair and jaw',19,18,{
  '....iiiii...',
  '..iihRHHHi..',
  '.iCRHHbbHHi.',
  '..iHbbHirci.',
  '.iHHibcssei.',
  'iHHiirrscssi',
  '.ii.iHirssi.',
  '....iirsii..',
  '.....irri...',
})
part('goggles pushed back',22,16,{
  '...iiiii.',
  '.iihgGggi',
  'iRRgTtigi',
  '.ihiggiii',
  '..iiiii..',
})

-- The near elbow folds low, just above the buckle.
part('rolled sleeve and upper grip',21,25,{
  '............iii.',
  '...........iGlli',
  '..iii......ilhhi',
  '.imwwi....iGlhli',
  'imwwwi...icghbi.',
  'iwwwwai.icssi...',
  '.iwwamiicssi....',
  '.iawmwacssi.....',
  '..imwacssi......',
  '...iarssi.......',
  '....irri........',
  '.....ii.........',
})
return s

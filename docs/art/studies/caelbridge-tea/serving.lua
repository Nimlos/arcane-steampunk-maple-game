-- Saloon tea seller. The saucer is part of the cabin, at (38,40) here.
local palette = require('palette')
for _, colour in ipairs({
  {'ink','#21182f'}, {'boot','#43263a'}, {'hide','#874039'},
  {'sun','#ffdd8a'}, {'milk','#fff1ce'}, {'shade','#a76c63'},
  {'sail','#fcd598'}, {'copper','#f39248'},
  {'wine','#7c254b'}, {'rose','#c84672'}, {'blush','#fc95a9'},
}) do palette[#palette+1] = colour end
local s = px.sprite{w=48,h=64,frames=72,palette=palette}
local key = {
  i='ink', e='outline', b='boot', h='hair', l='hair_l', C='copper',
  m='milk', w='linen_l', n='linen', a='shade', f='sail',
  G='sun', g='brass', c='skin_l', s='skin', r='skin_d',
  R='rose', d='wine', p='blush',
}

local pose = require('arcane.pose')
local skirt = {
  '.....iiiiiiiii...',
  '....iRRRdddddii..',
  '....ipRRddnnnni..',
  '...ipRRRddwwwni..',
  '...iRRRdddwwwwni.',
  '...iRRRdddmwwwni.',
  '..ipRRdRRdmwwwni.',
  '..iRRRdRRdmwwwni.',
  '..iRRddRRdmwwwni.',
  '.ipRRddRRdmwwwnni',
  '.iRRddRRddmwwwnni',
  '.iRRddRRddwwwwnni',
  '.iRRddRRddwwnwnai',
  'iRRRddRRddnaaandi',
  'iRRddRRRddddddddi',
  'iRRddRRRddddddddi',
  'iGgggRRddddddgggi',
  '.iiiiggggggggiii.',
  '.....iiiiiiii....',
}
local bow = {
  '..iii...',
  '.imwwi..',
  '.iwnnwwi',
  '..iiwnni',
  '..iwniai',
  '.iwniiai',
  'iwni.ii.',
  '.ii.....',
}
local flutter = {
  '..iii...',
  '.imwwi..',
  '.iwnnwwi',
  '..iiwnni',
  '.iwniiai',
  'iwni.iai',
  'iii..ii.',
}
local sweep = {
  '...iii...',
  '..imwwi..',
  '..iwnnwwi',
  '..iwwnani',
  '.iwniiani',
  'iwni..ii.',
  '.ii......',
}

-- The belt stays put while the shoulders tip forward over the saucer.
local bodice = {
  '......iiiii..',
  '.....imwfari.',
  '....imwwmwni.',
  '...ipRRdwmwni',
  '..ipRRRddwnni',
  '..iRRRdddGddi',
  '.ipRRRdddddi.',
  '.iRRRRdddddi.',
  '.iRRRdddddi..',
  '.iRRRdddddi..',
  '.imwwwwnnni..',
  '.iwnnnnaaai..',
}
local inclined = {
  '.......iiiii..',
  '......imwfari.',
  '.....imwwmwni.',
  '....ipRRdwmwni',
  '...ipRRRddwnni',
  '...iRRRdddGddi',
  '..ipRRRdddddi.',
  '..iRRRRdddddi.',
  '.iRRRRdddddi..',
  '.iRRRdddddi...',
  '.imwwwwnnni...',
  '.iwnnnnaaai...',
}
local low = {
  '.........iiiii..',
  '........imwfari.',
  '......imwwmwnni.',
  '.....ipRRdwmwnni',
  '....ipRRRdddGddi',
  '...iRRRdddddddi.',
  '..ipRRRddddddi..',
  '.iRRRRddddddi...',
  '.iRRRdddddi.....',
  '.imwwwwnnni.....',
  '.iwnnnnaaai.....',
}

local bun = {
  '...iii..',
  '..illhi.',
  '.iClhbi.',
  '.ilhbGi.',
  '.ihbgi..',
  '..igi...',
  '..i.....',
}
local profile = {
  '..iiii..',
  '.illhhi.',
  'iClhhbhi',
  'ilhbcchi',
  'ihbsseci',
  'ibrcsssci',
  '.ibsrsri',
  '.iGsrsi.',
  '.ihirii.',
  '..i.....',
}
local nod = {
  '..iiii..',
  '.illhhi.',
  'iClhhbhi',
  'ilhbbchi',
  'ihbsscci',
  'ibrsseci',
  '.iGssrsci',
  '.ihrssi.',
  '.iiiri..',
}
local lowered = {
  '..iiii..',
  '.illhhi.',
  'iClhhbhi',
  'ilhhbbhi',
  'ihbsscci',
  'ibrcsari',
  'iGssrsci',
  '.ihssii.',
  '.irii...',
}
local smile = {
  '..iiii..',
  '.illhhi.',
  'iClhhbhi',
  'ilhbcchi',
  'ihbsseci',
  'ibrcsssci',
  '.ibsrmci',
  '.iGsssi.',
  '.ihirii.',
  '..i.....',
}

-- The elbow tucks back and the forearm levels out. Keep the cuff,
-- fingers and palm registered to the cabin's saucer at (38,40).
local sleeve = {
  '..iiii..............',
  '.imwwwi.............',
  '.imwwwni............',
  '.iwwwnni............',
  '.iwnnnai............',
  '..inaai.............',
  '..ipRRdi............',
  '...iRRdi............',
  '...iRRddi...........',
  '...ipRRdi...........',
  '....iRRddi..........',
  '....ipRRRii.........',
  '.....iRRRRRii.......',
  '......iRRRRRmi......',
  '.......iidddmwniiiii',
  '.........iiinansssri',
  '............iiiiiii.',
}
local tucked = {
  '...iiii.......',
  '..imwwwi......',
  '..imwwwni.....',
  '..iwwwnni.....',
  '..iwnnnai.....',
  '...inaai......',
  '...ipRdi......',
  '...iRRdi......',
  '...iRRdi......',
  '...ipRdi......',
  '...iRRddi.....',
  '...ipRRRii....',
  '....iRRRRRiii.',
  '.....iRRRRRRmi',
}
local flourish = {
  '.....iiii.....',
  '....imwwwi....',
  '....imwwwni...',
  '....iwwwnni...',
  '....iwnnnai...',
  '....inaai.....',
  '...ipRRdi.....',
  '...iRRdi......',
  '..ipRRdi......',
  '..iRRRdi......',
  '..ipRRRiii....',
  '...iRRRRRRiii.',
  '....iRRRRRRRmi',
  '.....iiiddddmwniiiii',
}
local function part(frame, name, x, y, rows)
  s:cel(name, frame):grid(x, y, rows, key)
end

s:tag('Serving', 1, 72)
for frame = 1, 72 do
  local t = frame - 1
  local legs = s:cel('stance', frame)
  s:duration(frame, 100)
  pose.leg(legs, false, 24, 37, {26,60,27,49,'flat'}, 64)
  pose.leg(legs, true,  21, 37, {18,60,20,48,'flat'}, 64)
  part(frame, 'skirt', 14, 35, skirt)

  -- Zero-based cabin clock. Hold the dip, then meet the buyer's eyes.
  local lean = t >= 8 and t <= 19
  local dip = t >= 10 and t <= 17
  local deep = t >= 12 and t <= 15
  local look = t >= 23 and t <= 35
  local lift = (t >= 5 and t <= 6) or look or (t >= 50 and t <= 55)
  part(frame, 'bodice', 18, dip and 25 or 24, dip and low or lean and inclined or bodice)
  if t >= 13 and t <= 16 then
    part(frame, 'apron bow', 13, 33, sweep)
  elseif (t >= 10 and t <= 19) or (t >= 22 and t <= 23) then
    part(frame, 'apron bow', 14, 33, flutter)
  else
    part(frame, 'apron bow', 14, 33, bow)
  end

  local dx = t >= 7 and t <= 20 and math.min(t-6, 21-t, 5) or 0
  local dy = lift and -1 or deep and 4 or math.max(0, math.min(dx-1, 3))
  if lean then
    part(frame, 'bodice', 26, 24, {'..irri', '.irsri', '.iari'})
  end
  part(frame, 'bun', 19+dx+(lean and 1 or 0), 14+dy-(lean and 1 or 0), bun)
  part(frame, 'profile', 24+dx, 16+dy, dip and lowered or lean and nod or look and smile or profile)
  if t == 32 or t == 60 then
    s:cel('profile', frame):px(29, 20+dy, 'skin_d')
  end

  if dip then
    part(frame, 'sleeve', 20, 27, flourish)
    part(frame, 'sleeve', 20, 41, {sleeve[16], sleeve[17]})
  elseif lean then
    part(frame, 'sleeve', 20, 26, tucked)
    part(frame, 'sleeve', 20, 40, {sleeve[15], sleeve[16], sleeve[17]})
  else
    part(frame, 'sleeve', 20, 26, sleeve)
  end
end
return s

-- Terminal porter, 48x64. Bracing a passenger's camping kit on the quay.
-- Left profile. Anchor (24,64), eye two rows lower under the weight.
local palette = require('palette')
for _, colour in ipairs({
  {'ink','#21182f'}, {'boot','#43263a'}, {'hide','#874039'},
  {'red','#c35b39'}, {'copper','#f39248'}, {'sun','#ffdd8a'},
  {'milk','#fff1ce'}, {'shade','#a76c63'},
  {'pine','#244045'}, {'moss','#37705a'}, {'leaf','#609255'},
}) do palette[#palette+1] = colour end
local s = px.sprite{w=48, h=64, palette=palette}
local key = {
  i='ink', e='outline', b='boot', h='hide', l='leather_l',
  r='red', t='copper', G='sun', g='brass', o='brass_d',
  m='milk', w='linen_l', a='shade', n='linen_d',
  c='skin', s='skin_d', d='hair_l', D='hair',
  P='pine', M='moss', L='leaf',
}
local function part(name, x, y, rows)
  s:layer(name):grid(x, y, rows, key)
end

-- Bend both knees. The trailing heel lifts as the forward boot takes the load.
local pose = require('arcane.pose')
local legs = s:layer('stance')
local left = {}
function left:line(x, y, u, v, colour)
  legs:line(48-x, y, 48-u, v, colour)
end
function left:poly(points, colour)
  for _, point in ipairs(points) do point[1] = 48-point[1] end
  legs:poly(points, colour)
end
pose.leg(left, false, 21, 38, {18,59,23,49,'toe2'}, 64)
pose.leg(left, true,  24, 38, {27,60,29,49,'flat'}, 64,
         {pants_l='pants', hide='boot', boot='hide'})
legs:line(22,41,18,48,'pants_l')
legs:px(23,46,'ink')

-- The bedroll tilts with the pack. Show the curled end over the shoulder.
part('canvas pack', 21, 17, {
  '....iiiiii.......',
  '..iiLLLlhMi......',
  '.iLLLLLlhMMi.....',
  'iLLLLMMlhMMi.....',
  'iLLMMMMlhiPMi....',
  'iMMMMPPGgiPMi....',
  '.iPPPMMogiPMMi...',
  '.iMMMMMPPMMMPi...',
  '..iMMMMMMMMMPPi..',
  '..iMMMMMMLLLMPi..',
  '...iMMMMLLLlhMPi.',
  '...iMMMMLMMlhMPi.',
  '....iMMMMPPgMPPi.',
  '....iMMPPMMPPPPi.',
  '.....iPPPMMPPPPPi',
  '.....iPPPPPPPbbbi',
  '......iPPbbbhhii.',
  '.......ibhhiii...',
  '.......iiii......',
})
part('bedroll', 21, 13, {
  '.......iiii..',
  '.....iimwwni.',
  '...iimhbwwni.',
  '..imwwhbnnai.',
  '.imwwnnhaii..',
  'immmwnnai....',
  'iwannaii.....',
  'iwnwai.......',
  '.iaai........',
  '..ii.........',
})

part('waistcoat', 15, 24, {
  '...iiiii.......',
  '..imwwagi......',
  '..iwwgggoi.....',
  '.iggggoolhi....',
  '.iggooolllhi...',
  '.ioooolllhhi...',
  '.illlllhhhhbi..',
  '.illllhhhhhbbi.',
  '..illlhhhhbbbi.',
  '..illhhhhbbbbi.',
  '...ihhhbbbbbbi.',
  '...iibbbbiiiii.',
  '....iGGhhhhhbi.',
  '....iggibbbbbi.',
  '....iiillhhhhbi',
  '.....illhhhbbbi',
  '.....ihhbbiiii.',
  '.....iiiii.....',
})

-- Wool watch cap pulled back above a low brow and a cropped beard.
part('profile', 12, 18, {
  '..iiii..',
  '.iDbbbi.',
  '.issdbbi',
  '.issddbi',
  '.iessdbi',
  'icsdbdbi',
  '.idDDbi.',
  '.iwDbi..',
  '..ibi...',
  '...i....',
})
part('watch cap', 11, 15, {
  '......iii.',
  '....iittri',
  '..iittrrhi',
  '.ittrrrhi.',
  '.irrttrrhi',
  'itrrhiiii.',
  '.iii......',
})

part('shoulder strap', 14, 24, {
  '.......iii.',
  '.....iilhhi',
  '...iiGlhii.',
  '..iGlhbii..',
  '..iglbi....',
  '.ilhbi.....',
  '.ihbi......',
  'ihbi.......',
  '.ihbi......',
  '..ihbi.....',
  '...ihbi....',
  '....ihbi...',
  '.....ihi...',
})
part('rolled sleeve', 16, 27, {
  '.....iii....',
  '....imwwi...',
  '....iwwwai..',
  '....iwwwni..',
  '.....iwwnai.',
  'ii...iwnnai.',
  'isi.iimwwni.',
  'idsiwwnnaai.',
  '.iawwwnnaai.',
  '..iwnnaaai..',
  '...iiiiii...',
})
part('grip', 13, 29, {
  '..ii..',
  '.issii',
  'icsdsi',
  'issddi',
  '.iddDs',
  '..iiiD',
})
return s

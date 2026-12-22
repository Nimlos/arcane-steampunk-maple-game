-- Saloon student leaning in to follow the reader's page. 48x64, anchor (24,64).
local palette = require('palette')
for _, colour in ipairs({
  {'ink','#21182f'}, {'boot','#43263a'}, {'hide','#874039'},
  {'sun','#ffdd8a'}, {'milk','#fff1ce'},
  {'wine','#842c52'}, {'rose','#c95170'}, {'blush','#fc8991'},
}) do palette[#palette+1] = colour end
local s = px.sprite{w=48, h=64, palette=palette}
local key = {
  i='ink', e='outline', d='hair_d', h='hair', a='hair_l',
  c='skin_l', s='skin', t='skin_d', G='sun', g='brass',
  m='milk', w='linen_l', l='linen', k='linen_d',
  u='blush', r='rose', v='wine',
}
local function part(name, x, y, rows)
  s:layer(name):grid(x, y, rows, key)
end

-- Bend the knees under the pleats. The rear heel lifts under the seat.
local pose = require('arcane.pose')
local boots = s:layer('boots')
local left = {}
function left:line(x, y, u, v, colour)
  boots:line(48-x, y, 48-u, v, colour)
end
function left:poly(points, colour)
  for _, point in ipairs(points) do point[1] = 48-point[1] end
  boots:poly(points, colour)
end
pose.leg(left, false, 21, 42, {26,58,31,45,'push'}, 64)
pose.leg(left, true,  23, 42, {35,60,34,45,'flat'}, 64,
         {hide='boot', boot='hide'})

-- Brass braid turns with the hem. A long fold draws back to the hip.
part('skirt', 9, 40, {
  '..........iiiiiiiiii',
  '.....iiiiimwwwlllllki',
  '....imwwwwwwwllllllkki',
  '...imwwwwllllllkkkkkki',
  '...iwwwwllllkkkkkkkki',
  '..iwwwwllkkklllliiii',
  '..iwwwllkllllkiii',
  '..iwwllklwwwlki',
  '..iwwllklwwwlki',
  '.iwwllkklwwllkki',
  '.iwwllkklwwllkki',
  '.iwwllkklwwllkki',
  'iwwllkkllwwlllkki',
  'iwwllkkllwwlllkki',
  'iGGglkkllwwlllggi',
  'iwwlggggggggggkki',
  '.iiiwwllllllliii',
  '....iiiiiiiii',
})

part('rose shawl', 16, 27, {
  '....iiii',
  '...isttuii',
  '..imwwuurri',
  '..iwlGrrvrri',
  '.imlgrrvvrrri',
  '.iwlrruvvrrri',
  '.ilrruvvrrvrri',
  '.ikrrrvrrrvvri',
  '..ivvvrrrvvvri',
  '..illvrrrvvrvri',
  '...ilvrrvvrvvvi',
  '...ikvvvrrvvvri',
  '....iivrrvvvrvvi',
  '......ivvvvvrrvi',
  '.......iivrrvvvi',
  '.........ivvvvi',
  '..........iiii',
})

-- Tipped profile and the gilt comb behind the ear.
part('head', 14, 21, {
  '..iiii..',
  '.iaahhi.',
  'iahhhddi',
  'iccshhdi',
  'icesshdi',
  'iccsstsi',
  '..icsii.',
  '...iis..',
  '....it..',
})
part('pinned bun', 20, 19, {
  '..iii',
  '.iahhi',
  'iGhddi',
  'Ggddi',
  'gdgii',
  'dgi',
  'di',
})

-- Knuckles curling down over the forward knee below the folded cuff.
part('sleeve', 12, 32, {
  '..........iuuri',
  '..........irrri',
  '.........iirrvvi',
  '.........ilrrvvi',
  '.......iimwlvvi',
  '.....iiwmwwlki',
  '..iiimwwlwlki',
  '.iccswwllkki',
  'icstsiklkii',
  'istsstiii',
  '.iiiii',
})
return s

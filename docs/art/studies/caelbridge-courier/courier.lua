-- Founders' Plaza courier. Last delivery before the bell. Floor (24,64).
local palette = require('palette')
for _, colour in ipairs({
  {'ink','#21182f'}, {'boot','#43263a'}, {'hide','#874039'},
  {'sun','#ffdd8a'}, {'milk','#fff1ce'}, {'shade','#a76c63'},
  {'sail','#fcd598'}, {'blood','#a40f30'}, {'ruby','#ed3040'},
  {'wine','#560e2c'}, {'copper','#f39248'},
}) do palette[#palette+1] = colour end
local s = px.sprite{w=48, h=64, palette=palette}
local key = {
  i='ink', e='outline', b='boot', h='hide', l='leather_l',
  g='brass', G='brass_l', d='brass_d', S='sun', o='copper',
  m='milk', w='linen_l', a='shade', f='sail',
  c='skin_l', s='skin', r='skin_d', R='ruby', v='blood', V='wine',
  p='pants', P='pants_l', n='pants_d',
}
local function part(name, x, y, rows)
  s:layer(name):grid(x, y, rows, key)
end

-- First contact. The heel kicks back while the leading boot takes the weight.
local pose = require('arcane.pose')
local legs = s:layer('stride')
pose.leg(legs, false, 22, 38, {11,54,21,49,'hang'}, 64)
pose.leg(legs, true,  24, 38, {32,60,31,48,'flat'}, 64)
-- Close the diagonal seams where the turned boot cuts across the shin.
legs:line(13,52,14,52,'ink')
legs:line(11,53,12,53,'ink')
legs:line(17,53,18,53,'ink')
legs:px(19,52,'ink')
legs:px(26,43,'ink')

part('scarf tails', 2, 19, {
  '....iiiiii...............',
  '..iiRRRRvvii.............',
  '.iRRRvvvvvRRiii..........',
  'iRvvviiiiivvRRRiiii......',
  'iviii.....iivvvRRRRiiii..',
  'ii....iiiiiiiiiivvRRRRRii',
  '....iiRRRRRvvvvvvvvvvvvi.',
  '...ivvvvVVVVVVVVViiiiii..',
  '...iViiiiiiiiiiii........',
  '...ii....................',
})
part('far sleeve', 27, 26, {
  '.iii.....iii.',
  'igggi...icssi',
  'igggdi..isri.',
  '.iggdi.iGbi..',
  '..iggdiGdgi..',
  '..igggggdi...',
  '...igggddi...',
  '....igddi....',
  '.....iii.....',
})
part('sealed letter', 36, 19, {
  '.......iii.',
  '...iiiimmwi',
  'iiimmmmmwai',
  'iammmmmawwi',
  'iwaamRawwwi',
  'iwwwvvwwwii',
  '.iwwwwiii..',
  '.iwiii.....',
  '.ii........',
})
part('thumb', 35, 25, {
  '..ii.',
  '.icci',
  'issi.',
  '.ri..',
})

part('short jacket', 17, 26, {
  '.......iiiiii.',
  '......iGGSffgi',
  '.....iGGGgmgdi',
  '....iGGGggwgdi',
  '....iGGggwgdi.',
  '....iGgggwgdi.',
  '...iGGggwgdi..',
  '...iGgggwgdi..',
  '...iggggwgdi..',
  '..ibhhhbSSbi..',
  '..ibbbbbbbi...',
  '.iGggggiddgi..',
  'igggdddiiddi..',
  'iiiiiii...ii..',
})
part('windblown hair and profile', 23, 17, {
  '..ii..iiii..',
  '...iiPPPPpi.',
  '.iiPPppppppi',
  '..ippppnrci.',
  '.ippnsrssei.',
  'iiinrGsrsssi',
  '..ininnirsi.',
  '...ii.irri..',
})
part('scarf knot', 21, 24, {
  '...iiiiii...',
  '..iRRRRRRii.',
  '.iRvvvRRRvvi',
  '.ivVVvvvvVi.',
  '..ii.iiiii..',
})
part('satchel', 7, 27, {
  '...................ii',
  '..................ilb',
  '.................ilbi',
  '................ilbi.',
  '...............ilbi..',
  '..............ilbi...',
  '...ii........ilbi....',
  '..iooliii...ilbi.....',
  '..illlllliiilbi......',
  '.illlllllllli........',
  '.ihhhllllllbi........',
  '.ilhhSghhhhi.........',
  '.ihhbggbbbbi.........',
  'ihhhhbhhhhi..........',
  'ibhhhhhhhbi..........',
  '.iiibbbbbbi..........',
  '....iiiiii...........',
})
part('near sleeve and fist', 15, 27, {
  '........iiiii',
  '......iiSSGGi',
  '....iiSGGGGgi',
  '..iiGGGGgggi.',
  '.iGGGgggddi..',
  'iGGggdiiii...',
  'iGgdii.......',
  '.igggi.......',
  '..ibSGiiii...',
  '...ibbccssi..',
  '....iisrrri..',
  '......iiii...',
})
return s

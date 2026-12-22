-- Saloon reader, 48x64. Right profile, seated on the window bench.
local palette = require('palette')
for _, colour in ipairs({
  {'ink','#21182f'}, {'boot','#43263a'}, {'hide','#874039'},
  {'sun','#ffdd8a'}, {'milk','#fff1ce'}, {'shade','#a76c63'},
  {'sail','#fcd598'},
}) do palette[#palette+1] = colour end
local s = px.sprite{w=48, h=64, palette=palette}
local key = {
  i='ink', e='outline', b='boot', h='hide', l='leather_l',
  v='coat_l', p='coat', d='coat_d',
  m='milk', w='linen_l', u='linen', a='shade', f='sail',
  G='sun', g='brass', c='skin_l', s='skin', r='skin_d',
  D='pants_d', P='pants', L='pants_l',
}
local function part(name, x, y, rows)
  s:layer(name):grid(x, y, rows, key)
end

-- One heel on the floor, the other foot swinging clear of it.
local pose = require('arcane.pose')
local legs = s:layer('crossed boots')
pose.leg(legs, false, 21,43, {28,60,30,46,'flat'}, 64)
pose.leg(legs, true,  19,43, {38,54,32,41,'reach'}, 64)
legs:px(36,57,nil)
legs:px(28,58,'boot')
legs:line(27,60,28,61,'boot')
part('laces', 28, 47, {
  '.......l..',
  '..........',
  '........l.',
  '..........',
  '.........l',
  '.h........',
  '..........',
  '.h........',
})
-- The seated folds turn sharply at the raised knee under the book.
part('lap', 15, 39, {
  '...............iiii..',
  '..........iiiiiLPPPi.',
  '....iiiiiiLLPPPPPPPi.',
  '..iiLLLPPPPPPPPDDPPi.',
  '.iPPPPPPPPDDiiiDDiPPi',
  '.iPPPPDDiiDDDDDiiiLPi',
  '..iiiiiiDDDDDDDDi....',
  '........iiiiiiDDi....',
  '.............iDDi....',
})
part('waistcoat', 15, 28, {
  '......iiii...',
  '....iimwrai..',
  '...iLPwmwwi..',
  '..iLPPPwmgi..',
  '..iPPPDuwui..',
  '.iPPPPDDuDi..',
  '.iPPPPDDgDi..',
  '.iPPPDDDDDi..',
  'iPPPPDDDgDi..',
  'iPPPDDDDDDi..',
  'iPDDDDDDgDi..',
  'iDDDDDDDDi...',
  'ihhhbbggi....',
  '.ibbbbbbi....',
  '.iDDDDDi.....',
  '..iiiii......',
})
-- A tousled dark fringe and a glint on the spectacle rim.
part('profile', 17, 20, {
  '....ii.....',
  '..iiPPiiii.',
  '.iPLPPDDDDi',
  'iLPPDDDPDi.',
  '.iPDDrscci.',
  '.iDDcgGeci.',
  'iDDDrsscsci',
  '.iiDrsrssi.',
  '...iirrii..',
})
part('rolled sleeve', 16, 31, {
  '...iii.......',
  '..imwwi......',
  '..imwui......',
  '.imwwui......',
  '.iwwuai......',
  '.iwuua...iii.',
  'imwwwi.iimwui',
  'iwwuuiimwwuai',
  'iwuwwwuwwuai.',
  '.iuuuwuuaii..',
  '..iaaaiii....',
  '...iii.......',
})
part('far fingers', 37, 33, {
  '.ii.',
  'icri',
  'issi',
  'iri.',
  'ii..',
})
part('gilt travelogue', 26, 31, {
  '.ii.........ii',
  '.imwii....iimi',
  '.igwmmiiimwgi.',
  '..ipgwwawmvgi.',
  '..igppgfgppi..',
  '...ivpdgdpgi..',
  '...igppgpgi...',
  '....iggggi....',
  '.....iiii.....',
})
part('thumb on cover', 27, 35, {
  '.ii..',
  'icsii',
  'isssr',
  '.irri',
  '.iii.',
})
return s

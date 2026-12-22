-- Koi Ferry Terminal, right-facing touring soprano. Floor (24,64).
local palette = require('palette')
for _, colour in ipairs({
  {'ink','#21182f'}, {'boot','#43263a'}, {'hide','#874039'},
  {'sun','#ffdd8a'}, {'milk','#fff1ce'}, {'shade','#a76c63'},
  {'sail','#fcd598'}, {'wine','#560e2c'}, {'rose','#c73672'},
  {'petal','#f484ae'}, {'velvet','#89214e'},
}) do palette[#palette+1] = colour end
local s = px.sprite{w=48, h=64, palette=palette}
local key = {
  i='ink', e='outline', b='boot', h='hair', l='hair_l',
  v='velvet', p='petal', d='wine', r='rose',
  m='milk', w='linen_l', a='shade', f='sail', t='linen',
  G='sun', g='brass', J='rune', j='rune_d',
  c='skin_l', s='skin', u='skin_d',
}
local function part(name, x, y, rows)
  s:layer(name):grid(x, y, rows, key)
end

local pose = require('arcane.pose')
local legs = s:layer('stance')
pose.leg(legs, false, 25,37, {27,60,27,49,'flat'},64)
pose.leg(legs, true,  22,37, {20,60,22,48,'flat'},64)

-- Her far elbow is tucked in. Two fingertips tilt the ticket forwards.
part('far glove', 26, 27, {
  'iii',
  'itti',
  'iwtti',
  '.itti....iii',
  '.iwtai.iimwi',
  '..iwtaiwwti',
  '..iwggwtti',
  '...ittaii',
  '....iii',
})
part('boarding pass', 33, 24, {
  '....iii',
  '..iimmfi',
  'iimmgrfi',
  'imfgrri',
  '.iffii',
  '.iii',
  '.iwi',
})

-- Taper the train behind the boots, sweeping the braid up the front.
part('rose velvet', 11, 34, {
  '.........igggGGgi',
  '.........idvvvddi',
  '........irrrrvvvdi',
  '........iprvrprvdi',
  '.......iprrvrprvvi',
  '.......irrvvrrrvvdi',
  '......iprrvvrrrvvdi',
  '......irrvrprrrvvdi',
  '.....iprvvrprrrvvdi',
  '.....irrvvrprrrvvvdi',
  '.....irvvrprrrrvvvdi',
  '....irrvvrprrrvvvrdi',
  '....irvvdrrrrrvvvrdi',
  '...irrvdrprrrrvvvvdi',
  '...irvvdrprrrvvvvrvdi',
  '...irvvdrrrrrvvvvrvdi',
  '..irvvdrprrrrvvvvvgdi',
  '..ivvvdrprrrvvvvggvdi',
  '.irvvdrrrrrvvvggvdddi',
  '.irvvdrrrrrrggvdddii',
  'ivvvdrrrrGGgvddiii',
  'ivddrGGGGvdddii',
  'iGGggvvvvddii',
  'ivvvvvddiii',
  '.iiiiiii',
})
part('bodice', 19, 23, {
  '....iuusi',
  '...iussui',
  '.iicccsusi',
  'iprrsssrrri',
  'irrprrrprvi',
  'irvrrrvrrvi',
  'irvrrrrvvdi',
  '.ivrrrvvdi',
  '.ivrrrvvdi',
  '.ivrrrvvi',
  '.ivrrrvvi',
})
part('opera glove', 16, 28, {
  '...imwwi',
  '..imwwti',
  '..imwti',
  '.imwwti',
  '.imwti',
  'imwwti',
  'iwwtti',
  '.itwwtii',
  '..iawwGtii',
  '...iiggwwwi',
  '.....iitwti',
  '.......iii',
})
part('ermine and clasp', 16, 24, {
  '....iiii',
  '..iimmmwii',
  '.immmmmwwwiii',
  'imwwwmmmmwwwwi',
  'iwwttwwwmmwGti',
  'iwtwittwwwGJgi',
  'itimmiiittgjii',
  '.ii.....iiii',
})

-- A curled fringe, pearl drop and carmine lip.
part('profile', 19, 16, {
  '...iiiii',
  '..ilhllhi',
  '.ilhhrccci',
  '.ihhbccsci',
  'ilhhsccesi',
  'ihbGussccsi',
  '.ihmbsscri',
  '.ibihiusci',
  '..ii..iiii',
})
part('bell hat', 16, 12, {
  '......iiiii',
  '....iipprrri',
  '...ipprrrrvvi',
  '...irrrvvvddi',
  '..iggGGGGgggiii',
  '.ipprrrrrrrrrrvi',
  'irvvvddiiiiiiii',
  '.iiiiii',
})
part('plume', 9, 8, {
  '....iiiii',
  '..iipmpppi',
  '.ipmpprrrpi',
  'ipppprvviipi',
  'iprrvii...iri',
  'irvii.....ivi',
  'ivi......iGgi',
  '.i.......iJji',
  '..........ii',
})
return s

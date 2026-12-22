-- Saloon observer, 48x64. The telescope cup begins at (32,27).
local palette = require('palette')
for _, colour in ipairs({
  {'ink','#21182f'}, {'boot','#43263a'}, {'hide','#874039'},
  {'sun','#ffdd8a'}, {'milk','#fff1ce'}, {'sail','#fcd598'},
  {'copper','#f39248'},
}) do palette[#palette+1] = colour end
local s = px.sprite{w=48, h=64, palette=palette}
local key = {
  i='ink', e='outline', b='boot', h='hide', l='leather_l', d='leather',
  m='milk', w='linen_l', n='linen', a='linen_d', f='sail',
  G='sun', g='brass', o='copper', T='rune', t='rune_d',
  c='skin_l', s='skin', r='skin_d', S='iron_l', j='iron',
}
local function part(name, x, y, rows)
  s:layer(name):grid(x, y, rows, key)
end

-- Bend into the glass, weight on the forward boot.
local pose = require('arcane.pose')
local legs = s:layer('stance')
pose.leg(legs, false, 20,40, {26,60,28,49,'flat'},64)
pose.leg(legs, true,  18,40, {15,58,21,50,'push'},64)
-- Close the contours at the sloping seams and turn the lifted heel.
legs:px(18,45,'ink')
legs:px(24,46,'ink')
legs:line(22,52,22,53,'ink')
legs:px(30,52,'ink')
legs:px(16,57,'boot')
legs:px(17,57,'ink')
legs:px(15,58,'hide')
legs:px(16,58,'boot')
legs:px(25,60,'boot')
legs:px(26,60,'boot')

part('field coat', 13,29, {
  '..........iiiiii',
  '........iifwwnni',
  '......iilllhnani',
  '.....illlddhhai',
  '....illldddhhi',
  '...illlddddhhi',
  '..illlddddhhi',
  '..ildddddhhi',
  '.ilddddhhhi',
  '.idddhhhhbi',
  '.ihhhhbbggi',
  'ibbbbbgGGi',
  'illhhhbiii',
  'iddhhhhi',
  'ihhhbbi',
  'iiiiii',
})
part('knapsack', 10,26, {
  '......iiii',
  '....iifogli',
  '...ifoollldi',
  '..iglllllldi',
  '.igllllllddi',
  '.illllldddbi',
  'illldddbbbi',
  'iddbbbgGhhi',
  'ibbllddghhi',
  '.ilddddhhi',
  '.idddhhhi',
  '..ibbbbi',
  '...iiii',
})

part('windblown whiskers', 25,23, {
  '..iiii',
  '.iSSjji',
  'iSSjjjji',
  'iSjSSrci',
  'ijscssec',
  'ijrsssci',
  'ijjSwmmi',
  '.ijjSjsi',
  '..iiiii',
})
part('linen sun hat', 19,18, {
  'ii',
  'iTii....iiiii',
  '.iTTi.iiwwwnni',
  '..ittimwwwnnni',
  '...iigwnnaabbi',
  '....iGbbbnwwnni',
  '..iimwwwnniiii',
  '.iwnnniiii',
  '..iiii',
})

-- Raised arm and brass watch below the fingers on the focus ring.
part('sleeve', 22,31, {
  '..iiii',
  '.ifolli......iGgi',
  'iolllddi.....ioGi',
  'illlddddi...illdi',
  '.ilddddddi.illdi',
  '..iddddddiillddi',
  '...ihdddddllddi',
  '....ihdddddddi',
  '.....ibhhhhhi',
  '......iiiiii',
})
part('fingers', 36,27, {
  '...ii',
  '..icsi',
  '.icsri',
  'icssi',
  'isri',
  'iGgi',
})
return s

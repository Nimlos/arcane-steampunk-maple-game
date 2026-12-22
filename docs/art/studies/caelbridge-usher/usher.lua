-- Koi Ferry Terminal usher, left profile, feet at (24,64).
-- The open glove sweeps towards the boarding arch.
local palette = require('palette')
for _, colour in ipairs({
  {'ink','#21182f'}, {'boot','#43263a'}, {'hide','#874039'},
  {'sun','#ffdd8a'}, {'milk','#fff1ce'}, {'shade','#a76c63'},
  {'navy','#253251'}, {'serge','#35507a'}, {'welt','#6586ab'},
}) do palette[#palette+1] = colour end
local s = px.sprite{w=48, h=64, palette=palette}
local key = {
  i='ink', e='outline', h='pants_d', k='pants',
  a='hide', b='hair_l', f='skin_d', c='skin',
  n='navy', v='serge', w='welt', t='rune',
  m='milk', l='linen_l', u='linen', d='linen_d',
  G='sun', g='brass', B='brass_d',
}
local function part(name, x, y, rows)
  s:layer(name):grid(x, y, rows, key)
end

-- Weight over the back heel, front knee bent gently towards the arch.
local pose = require('arcane.pose')
local legs = s:layer('stance')
local left = {}
function left:line(x, y, u, v, colour)
  legs:line(49-x, y, 49-u, v, colour)
end
function left:poly(points, colour)
  for _, point in ipairs(points) do point[1] = 49-point[1] end
  legs:poly(points, colour)
end
pose.leg(left, false, 23, 37, {21,60,22,49,'flat'}, 64)
pose.leg(left, true, 27, 37, {28,60,29,49,'flat'}, 64,
         {pants_l='pants', hide='boot', boot='hide'})
legs:line(21,46,21,49,'pants_l')
legs:px(19,62,'ink')
legs:px(26,62,'ink')
legs:px(24,63,nil)

part('pleated linen', 16, 36, {
  '.....iiiiiiii....',
  '....illlluuudi...',
  '....illlluuudi...',
  '...illlluuuuudi..',
  '...imllluuluudi..',
  '..ilmllluuluuddi.',
  '..imllluulluuddi.',
  '.ilmluluulluuddi.',
  '.imllulmulluudddi',
  'ilmllulmullluuddi',
  'illluullluuluuddi',
  '.iiuuddduudduddi.',
  '...iiiiiiiiiiii..',
})

part('invitation', 2, 24, {
  '.iii.................',
  'immii.ii..........iii',
  '.immmimi.......iiiwwv',
  '..immmliiii..iivvvvnn',
  '...illlGgvviivvvvnnni',
  '....iiigGvvvvvvnnnii.',
  '.......igvvvnnnnii...',
  '........iinnnnii.....',
  '..........iiii.......',
})

part('braided jacket', 18, 24, {
  '....iiiiii...',
  '...imllluvi..',
  '..iwmtlvvvni.',
  '.iwwtgvvvvni.',
  '.ivvvvnvnnni.',
  '.iGgggGvnnni.',
  '.ivvvvnvnni..',
  '..iGggGvnni..',
  '..ivvvnvnni..',
  '..innnnnnni..',
  '..iGGggggBi..',
  '..igBnnnnnni.',
  '.ivivvvvvnni.',
  '.iginnvvvnni.',
  '.i...iinnnnni',
  '.......iiiiii',
})

-- The near glove rests on her hip with a sliver of air inside the elbow.
part('elbow', 26, 25, {
  '.iiii.....',
  'iGGggi....',
  'iwvvvni...',
  '.ivvvvni..',
  '..invvni..',
  '...invvni.',
  '....invni.',
  '.....ivni.',
  '....iGgni.',
  '..iimlGgi.',
  '.immluii..',
  '.illui....',
  '..iii.....',
})

-- Warm cheek, swept hair and a small drop earring in front of the bun.
part('profile', 19, 16, {
  '..iiii.......',
  '.ihkkhi..ii..',
  '.ihhhhhiikki.',
  '.icfbhhiihhhi',
  '.iefbfhhghhhi',
  'icffbbfhiihi.',
  '.ifabGhi..i..',
  '.ifbagi......',
  '..iiibi......',
})
part('pillbox and feather pin', 18, 11, {
  '..........iii',
  '.........iGGi',
  '.....iiiiggi.',
  '..iiiwwvigi..',
  '.iwwvvvGgi...',
  '.ivvvGGgi....',
  '.iGGgBii.....',
  '..iii........',
})
return s

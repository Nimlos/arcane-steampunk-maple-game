-- Koi saloon customer, 48x64. A bow of thanks, thumb hooked in the strap.
-- Feet at (24,64). The cabin draws the porcelain behind the fingertips.
local palette = require('palette')
for _, colour in ipairs({
  {'ink','#21182f'}, {'boot','#43263a'}, {'hide','#874039'},
  {'sun','#ffdd8a'}, {'milk','#fff1ce'}, {'shade','#a76c63'},
  {'sail','#fcd598'},
}) do palette[#palette+1] = colour end
local s = px.sprite{w=48, h=64, palette=palette}
local key = {
  i='ink', e='outline', b='boot', h='hide', l='leather_l',
  H='hair', L='hair_l', D='hair_d', G='sun', g='brass',
  m='milk', w='linen_l', n='linen', a='shade', f='sail',
  c='skin_l', s='skin', r='skin_d', T='rune_l', t='rune', d='rune_d',
}
local function part(name, x, y, rows)
  s:layer(name):grid(x, y, rows, key)
end

-- Bend the front knee, weight still on the trailing heel.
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
pose.leg(left, false, 24, 37, {27,60,28,49,'flat'}, 64)
pose.leg(left, true,  21, 37, {20,60,22,49,'flat'}, 64)
legs:line(20,43,19,48,'pants')
legs:line(25,43,25,48,'pants_l')

-- The index finger curls over the handle at (14,36).
part('reach', 14, 28, {
  '......iii.',
  '.....iwnni',
  '.....iwnni',
  '.....innai',
  '...iiwnnai',
  '..iGwnnnai',
  '.icgnwnnai',
  'icssiaaai.',
  'sssriiii..',
  '.iii......',
})

part('cutaway jacket', 18, 24, {
  '...iiii.....',
  '..iwwnnii...',
  '.imwmwwnni..',
  '.iwwwwwnaai.',
  'iwwnwwwnnai.',
  'iwwnwwwnnai.',
  'iwwgwwwnnai.',
  '.iwnwwnnnai.',
  '.iwnwwnnnai.',
  '.iwnwwnnnai.',
  '..iwnwnnnnai',
  '..iGghhhbbbi',
  '..iggbbbbbi.',
  '..iwnwnnnnai',
  '..iwnwwnnnai',
  '.iwniwwnnnai',
  '.inniiwnnnai',
  '.iii..iinnaai',
  '........iiiii',
})
part('satchel strap', 21, 26, {
  'ihhi.....',
  'ilhhi....',
  '.ilhhi...',
  '..ilhhi..',
  '...ilhhi.',
  '....ilhhi',
  '.....ihhi',
  '......ihhi',
  '.......ihi',
  '.......ihi',
  '.......ihi',
})
part('brass clasp', 26, 36, {
  '.iiiiiii.',
  'iillllhhi',
  'ilhhhhbbi',
  'ihhhghbbi',
  'ibbGGgbbi',
  'ihbgghbbi',
  'ihhhhbbbi',
  '.ibbbbbi.',
  '..iiiii..',
})

-- Tucked elbow. The near hand gathers the strap above the bag.
part('sleeve', 21, 26, {
  '....iii...',
  '...imwwi..',
  '...iwwwni.',
  '..iiwwwni.',
  '.icsiwwni.',
  'icssiwwnni',
  'issrgwwnni',
  '.iiignwnni',
  '....iannai',
  '.....iaai.',
  '......ii..',
})
part('silk knot', 16, 23, {
  '.....iiii.',
  '...iiTttdi',
  '..iTttddi.',
  '.itttdi...',
  '..iitdi...',
  '....idi...',
  '.....i....',
})
part('windblown fringe', 15, 16, {
  '...ii.ii.',
  '.iiLLiHi.',
  'iLLHHHHHi',
  '.iHHHDHDi',
  '.iccsDHDi',
  '.iessrsDi',
  'icsssrDi.',
  '.irsrri..',
  '..issii..',
  '...ii....',
})
return s

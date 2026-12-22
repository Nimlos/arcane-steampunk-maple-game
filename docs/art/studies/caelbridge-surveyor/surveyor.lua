-- Founders' Plaza lift surveyor, 48x64. Looking left over an unfolded
-- elevation to check the span of the arch. Floor anchor (24,64).
local palette = require('palette')
for _, colour in ipairs({
  {'ink','#21182f'}, {'boot','#43263a'}, {'hide','#874039'},
  {'sun','#ffdd8a'}, {'milk','#fff1ce'}, {'shade','#a76c63'},
}) do palette[#palette+1] = colour end
local s = px.sprite{w=48, h=64, palette=palette}
local key = {
  i='ink', e='outline', b='boot', h='hide', p='pants', d='pants_d',
  a='pants_l', c='skin', r='skin_d', u='hair_l', f='hair',
  t='rune_d', T='rune', k='iron_d', G='sun', g='brass',
  m='milk', w='linen_l', l='linen', v='shade',
}
local function part(name, x, y, rows)
  s:layer(name):grid(x, y, rows, key)
end

-- Weight over the back heel, forward knee just unlocked.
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
pose.leg(left, false, 24, 37, {28,60,28,48,'flat'}, 64)
pose.leg(left, true,  22, 37, {20,60,21,49,'flat'}, 64)

-- The front vent parts just above the knee.
part('storm coat', 18, 24, {
  '.....iiiiii...',
  '....iwwTTti...',
  '...iTGwtTtti..',
  '..iTtlTtttki..',
  '..ittlttttki..',
  '.itttttttkki..',
  '.ittgttttkki..',
  '.ittttttkkki..',
  '.ittttttkkki..',
  '..itttttkki...',
  '..itttttkki...',
  '..itttttkki...',
  '..itttttkki...',
  '..itttttkki...',
  '..igGhhhbbi...',
  '..igghbbbbi...',
  '..itktttkki...',
  '..itktttkkki..',
  '.ittigttkkki..',
  '.ittittttkkki.',
  '.itikttttkkki.',
  'itikitttttkki.',
  'iti.itgtttkkki',
  'ii..iittttkkki',
  '......iiigggki',
  '.........iiiii',
})

-- Scalloped curls and a glint across the raised spectacle rim.
part('profile', 19, 16, {
  '...iiiii..',
  '..iappdpdi',
  '..irrddpdi',
  '.iGGgrdddi',
  '.iGewgrudi',
  '.icGruufdi',
  '..iruufGi.',
  '..iruffi..',
  '...iii....',
})

part('bent sleeve', 19, 26, {
  '.......iii..',
  '......iTTti.',
  '......itttki',
  '......itttki',
  '......itttki',
  '......ittkki',
  '......ittkki',
  '.....iittkki',
  '..iiGTTttkki',
  '.ittgttttkki',
  '.ittgtttkkki',
  '..ikkkkkkki.',
  '...iiiiiii..',
})

-- The drawing of the lift continues across the shadow of the fold.
part('folded elevation', 9, 28, {
  '.iii.........',
  '.immii...iii.',
  '.imwmwiimwli.',
  '.iwwwwlwwllli',
  '..iwtwlwtwlli',
  '..itwtltwtwli',
  '..itwtltwtwli',
  '...iwttltttli',
  '...iwwlwwlli.',
  '....iiillii..',
  '.......ii....',
})
part('pinching the corners', 10, 33, {
  'ii.......ii..',
  'iri.....icri.',
  'iufi....irui.',
  '.ifi...irufi.',
  '..i.....iii..',
})
return s

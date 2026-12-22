-- Glasswater Landing pier steward, facing left. 48x64 study, floor (24,64).
-- The right hand welcomes arrivals while the left gathers the ferry line.
local palette = require('palette')
for _, colour in ipairs({
  {'ink','#21182f'}, {'boot','#43263a'}, {'hide','#874039'},
  {'sun','#ffdd8a'}, {'milk','#fff1ce'}, {'shade','#a76c63'},
  {'indigo','#292052'},
}) do palette[#palette+1] = colour end
local s = px.sprite{w=48, h=64, palette=palette}
local key = {
  i='ink', e='outline', b='boot', h='hide', l='leather_l',
  m='milk', w='linen_l', a='shade', t='linen', d='linen_d',
  G='sun', g='brass', y='brass_l', u='rune', v='rune_d', n='indigo',
  c='skin_l', s='skin', r='skin_d', S='iron_l', j='iron',
  P='pants_l', p='pants', q='pants_d',
}
local function part(name, x, y, rows)
  s:layer(name):grid(x, y, rows, key)
end

-- Brace the forward knee under the chin, rear heel planted behind the coil.
local pose = require('arcane.pose')
local legs = s:layer('dock boots')
local left = {}
function left:line(x, y, u, v, colour)
  legs:line(48-x, y, 48-u, v, colour)
end
function left:poly(points, colour)
  for _, point in ipairs(points) do point[1] = 48-point[1] end
  legs:poly(points, colour)
end
pose.leg(left, false, 22, 37, {20,60,20,48,'flat'}, 64)
pose.leg(left, true,  26, 37, {28,60,26,49,'flat'}, 64,
         {pants_l='pants', hide='boot', boot='hide'})
legs:line(19,41,19,48,'ink')
legs:line(20,41,20,48,'pants_l')
legs:line(25,44,25,48,'pants_l')

part('welcome', 8, 26, {
  '...........iii',
  '...........iwwi',
  '..........iwwti',
  'iii..ii...iwtti',
  'icciiisi.iwttdi',
  '.icssssiimwtdi',
  '..irrssriwttdi',
  '....iissriddi',
  '......irrrdi',
  '......iiii',
})

-- Sea-green waistcoat, folded collar and brass clasp.
part('waistcoat',18,24,{
  '...iiiiiii',
  '..iwrsrwtti',
  '.iumwstwwvvi',
  '.igvwtwvvvvvi',
  'iGguwwvvvnnni',
  'iuvvtvvvnnnni',
  'ivvvvvvnnnni',
  'ivvvvvvnnnni',
  '.ivvvvnnnni',
  '.ivvvvnnnni',
  '.ihGGghbbbi',
  '.ibgghbbbbi',
  '.iPppppqqqqi',
  '.iPppqpqqqqi',
  '.iPppqpqqqqi',
  '.iPpqqipppqi',
  '.iPqqi.ipppi',
})

-- Silver plait with a brass tie, clear of the line below.
part('plait',25,19,{
  '.iii',
  'iSSji',
  'ijwSji',
  '.ijjSSi',
  '..iSjjji',
  '...iSwji',
  '....ijjSi',
  '.....iSji',
  '.....iGgi',
  '......iSSi',
  '......ijji',
  '.......ii',
})
part('swept fringe and hoop',19,16,{
  '.iiiii',
  'imwwSSi',
  'iwSSSSji',
  '.icsSjji',
  'icesrSji',
  'icssrsji',
  '.israSGi',
  '.icssrgi',
  '..iiirr',
})

part('nose',18,21,{'icc'})

part('rolled sleeve',24,26,{
  '..iiii',
  '.imwwwi',
  '.iwwwtti',
  '.iwwttdi',
  '.iwtttdi',
  '..ittddi',
  '..imwwwi',
  '..iwwtti',
  '..iccsi',
  '..icssi',
  '.icssri',
})

-- Two turns around the palm. Leave the eye of the coil open.
part('ferry line',25,35,{
  '....iiiiii',
  '..iiGGyyygi',
  '.iGyglllyggi',
  '.iygi....igli',
  'iGgli....igli',
  'iygli....igli',
  'iygli....igli',
  'iygli....igli',
  'iglli....igli',
  'iglli....igli',
  'iglli....igli',
  '.iglli..iggli',
  '.ilgggiigggi',
  '..ihggyygli',
  '...iilllii',
  '....iiii',
})
part('grip and tucked end',24,36,{
  '..iccssi',
  '..iccssri',
  '..issrri',
  '..irrii',
  '.iGyggi',
  '..iggli',
  '...iiygi',
  '.....igi',
  '.....ili',
  '.....ii',
})
return s

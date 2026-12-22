-- Central Station conductor. A left-facing 48x64 study for Caelbridge.
-- Floor (24,64). First Crossing idle eye line y20, shoulder y26, knee y49.
local palette = require('palette')
for _, colour in ipairs({
  {'ink','#21182f'}, {'boot','#43263a'}, {'hide','#874039'},
  {'sun','#ffdd8a'}, {'milk','#fff1ce'}, {'shade','#a76c63'},
  {'sail','#fcd598'}, {'indigo','#292052'},
  {'lilac','#ac88ff'},
}) do palette[#palette+1] = colour end
local s = px.sprite{w=48, h=64, palette=palette}
local key = {
  i='ink', e='outline', b='boot', h='hide', l='leather_l',
  v='coat_l', p='coat', d='coat_d', n='indigo',
  m='milk', w='linen_l', a='shade', f='sail',
  G='sun', g='brass', L='lilac',
  c='skin_l', s='skin', r='skin_d', S='iron_l', j='iron', k='iron_d',
}
local function part(name, x, y, rows)
  s:layer(name):grid(x, y, rows, key)
end

-- Use the traveller's boot and trouser cut. Reflect the stance about the
-- floor anchor, with the supporting heel a little closer to the hips.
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
pose.leg(left, false, 23, 37, {20,60,22,48,'flat'}, 64)
pose.leg(left, true,  25, 37, {27,60,27,49,'flat'}, 64,
         {pants_l='pants', hide='boot', boot='hide'})
legs:line(21,43,20,48,'pants_l')
legs:line(19,44,19,45,'ink')
legs:px(21,61,'hide')

-- The short frock coat opens over the forward thigh.
part('uniform', 18, 24, {
  '....iiiiii...',
  '...ifmwwapi..',
  '..ivwLgpvppi.',
  '.ipvmgpppddi.',
  '.ippwpppdddi.',
  'ivppvpppdddi.',
  'ipgpppppdddi.',
  'ipppppppdddi.',
  'ipppppppdddi.',
  'ipgppppdddi..',
  'ippppppdddi..',
  'ippppppdddi..',
  '.ipppppdddi..',
  '.ippppddddi..',
  '.iiiiiiiiii..',
  '.ihGGhhhbbbi.',
  '.iiggiibbbbi.',
  '.ipippdddddi.',
  '.ipipppppddi.',
  '.iiinppppddi.',
  '...iinpppdddi',
  '.....iinnpddi',
  '.......iiiiii',
})

-- Eight-pixel profile, the shortened nose above a silver lip.
part('head', 19, 16, {
  '..iiii..',
  '.ijjjji.',
  'ijjkkjji',
  '.icsrSji',
  '.iesssji',
  'icssrski',
  'imwSSsi.',
  '.irjsji.',
  '..iii...',
})
part('peaked cap and wing pin', 16, 13, {
  '....iiiiii..',
  '..iivvvpppi.',
  '..ippGGGppdi',
  '..iGggpdddi.',
  '.iigdddddi..',
  'iiiiiiiiii..',
})

-- The elbow rests against the waist. The near glove holds the book open.
part('sleeve', 17, 26, {
  '........iiii.',
  '.......iGggi.',
  '.......ivppdi',
  '.......ivppdi',
  '.......ippddi',
  '.......ippddi',
  '.......ippddi',
  '......iippddi',
  '...iiGvpppddi',
  '...igpppppddi',
  '...igppppddi.',
  '...igdddddi..',
  '....iiiiii...',
})
part('ticket ledger', 9, 29, {
  '.ii.........',
  'imwii....ii.',
  'ihfwwiiimmi.',
  '.ihlawimwli.',
  '.ibhlhaali..',
  '..ibhllhi...',
  '...ibhhbimww',
  '....ibbiwwaa',
  '.....iiiiii.',
})
return s

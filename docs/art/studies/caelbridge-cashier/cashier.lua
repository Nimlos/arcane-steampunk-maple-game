-- Koi Ferry cashier. Right-facing 48x64 study, cropped at the window sill.
-- Eye (25,44), sill y63. The ticket clears the right jamb at world x35.
local palette = require('palette')
for _, colour in ipairs({
  {'ink','#21182f'}, {'boot','#43263a'}, {'hide','#874039'},
  {'sun','#ffdd8a'}, {'milk','#fff1ce'}, {'shade','#a76c63'},
  {'sail','#fcd598'},
}) do palette[#palette+1] = colour end
local s = px.sprite{w=48, h=64, palette=palette}
local key = {
  i='ink', e='outline', b='boot', h='hide', a='shade',
  m='milk', w='linen_l', l='linen', d='linen_d',
  c='skin_l', s='skin', r='skin_d', S='iron_l', j='iron',
  G='sun', g='brass', f='sail', t='rune', u='rune_d',
  V='pants_l', v='pants', p='pants_d',
}
local function part(name, x, y, rows)
  s:layer(name):grid(x, y, rows, key)
end

-- He leans over the counter in a buttoned waistcoat and jade bow.
part('waistcoat', 16, 48, {
  '....iiiiii...',
  '...imwwrlli..',
  '..iVVmwttuti.',
  '.iVVvVwtguui.',
  '.iVvvVvwlppi.',
  '.ivvvvVvlppi.',
  '.ivvvvvVvppi.',
  '.ivvvvvvgppi.',
  '.ivvvvvvvppi.',
  '.ivvvvvvvppi.',
  '.ivvvvvvgppi.',
  '.ivvvvvvpppi.',
  '.ivvvvpppppi.',
  '.ipppppppppi.',
  '.ihhhhggbbbi.',
  '.iiiiiiiiiii.',
})

-- High forehead, silver temples and a dark, upturned moustache.
part('profile', 20, 40, {
  '..iiii...',
  '.iSccci..',
  'iSSccssi.',
  'iSjcshhi.',
  'ijcssesi.',
  'ijrsrssci',
  '.ijshbbbi',
  '..irrsri.',
  '...iiii..',
})

-- His rolled sleeve rests on the ledge, lifting the forearm to the window.
part('sleeve and forearm', 16, 50, {
  '...iii.......',
  '..imwwi......',
  '.imwwwli.....',
  '.iwwwlli.....',
  'iwwwlli......',
  'iwwllli....ii',
  'iwwllli..iicc',
  'imwwwliiiccss',
  'iwwlllwcsssrr',
  '.illdwwssrrii',
  '.irslllrrii..',
  '..irraaii....',
  '...iiii......',
})

-- The thumb covers only the lower left corner, leaving the punch visible.
part('punched ferry ticket', 27, 52, {
  '...iiiiii',
  '..immwGwi',
  '..iwbwGwi',
  '.iicwfggi',
  'cccssiiii',
  'sssri....',
  'rrii.....',
  'ii.......',
})
return s

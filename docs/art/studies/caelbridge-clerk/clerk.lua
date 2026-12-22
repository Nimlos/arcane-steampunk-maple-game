-- Founders' Plaza commission clerk, 48x64. She looks up mid-signature.
-- Left profile, counter at (24,64). Eye y44 and waist y58.
local palette = require('palette')
for _, colour in ipairs({
  {'ink','#21182f'}, {'hide','#874039'}, {'red','#c35b39'},
  {'copper','#f39248'}, {'sun','#ffdd8a'}, {'milk','#fff1ce'},
  {'shade','#a76c63'},
}) do palette[#palette+1] = colour end
local s = px.sprite{w=48, h=64, palette=palette}
local key = {
  i='ink', e='outline', d='hair_d', h='hide', r='red', o='copper',
  G='sun', g='brass', c='skin_l', s='skin', a='skin_d',
  m='milk', w='linen_l', l='linen', b='shade',
  T='rune_l', t='rune', v='rune_d', p='pants_d',
}
local function part(name, x, y, rows)
  s:layer(name):grid(x, y, rows, key)
end

part('far sleeve', 15, 50, {
  '.....iii.',
  '....iwwli',
  '....iwlli',
  '....illbi',
  '...iwllbi',
  '.iiilllbi',
  'ivgwwllbi',
  'ivgwllbbi',
  'ivvllbbi.',
  '.iiiiii..',
})

-- High linen collar, ribbon and brass buttons on the fitted waistcoat.
part('waistcoat', 19, 47, {
  '....iaaii...',
  '...imwwwwi..',
  '..itwmwwvvi.',
  '.itvGmwvvvpi',
  '.ivdhwvvvvpi',
  'itvmwvvvvvpi',
  'itvwvvvvvvpi',
  'ivtvvvvvvppi',
  'ivGvvvvvppi.',
  '.ivvvvvvppi.',
  '.ivvvvvvppi.',
  '.igvvvvvppi.',
  '.ivvvvvvppi.',
  '.ivvvvvvvppi',
  '.ivvvvvvvppi',
  '.igvvvvvvppi',
  '.ivvvvvvvppi',
})
part('twist and comb', 24, 36, {
  '..iii..',
  '.iorri.',
  'iorrhhi',
  'irrhhdi',
  '.ihddi.',
  '..iGgi.',
  '...ii..',
})
part('profile', 20, 40, {
  '..iiii..',
  '.iorrrhG',
  'irrhrhhi',
  '.icsrhhi',
  '.iessshi',
  'icssaGdi',
  '.icsagi.',
  '..iaai..',
})

-- The near elbow comes forward and the free palm rests flat on the desk.
part('near sleeve', 24, 50, {
  '...iii..',
  '..imwwi.',
  '..imwwli',
  '..iwwwli',
  '..iwwlli',
  '...iwlli',
  '...illbi',
  '..iwwlli',
  '.iGwwlli',
  'ivgwwlli',
  'ivvllbi.',
  '.ivbbi..',
  '..iii...',
})
part('resting fingers', 20, 60, {
  '...ii.',
  '..icss',
  '.icsaa',
  '.iiiii',
})

-- A split teal vane, short brass shaft and fine nib at the counter.
part('quill', 8, 46, {
  'ii.........',
  'iTi........',
  'iTtii......',
  'itTtti.....',
  '.iTtvi.....',
  '.itTvi.....',
  '..ivTvi....',
  '...iGgi....',
  '....igi....',
  '....iGgi...',
  '.....igi...',
  '.....igi...',
  '......igi..',
  '......igi..',
  '......igi..',
  '.......igi.',
  '.......iGi.',
  '........i..',
})
part('writing fingers', 12, 55, {
  'iiiii',
  'icGsi',
  'icsci',
  'isagi',
  '.iigi',
})
return s

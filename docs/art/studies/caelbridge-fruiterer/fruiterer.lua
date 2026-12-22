-- Plaza fruiterer. The counter at world (79,249) hides the lower body.
-- Left-facing, 48x64. Eye y44; shoulder y50; apron ties y59.
local palette = require('palette')
for _, colour in ipairs({
  {'ink','#21182f'}, {'copper','#f39248'}, {'red','#c35b39'},
  {'sun','#ffdd8a'}, {'milk','#fff1ce'}, {'shade','#a76c63'},
}) do palette[#palette+1] = colour end
local s = px.sprite{w=48, h=64, palette=palette}
local key = {
  i='ink', e='outline', c='skin_l', s='skin', d='skin_d', a='shade',
  h='hair', H='hair_l', b='hair_d', t='rune', T='rune_l', u='rune_d',
  m='milk', w='linen_l', l='linen', k='linen_d',
  P='pants_l', p='pants', n='pants_d',
  G='sun', g='brass', o='copper', r='red',
}
local function part(name, x, y, rows)
  s:layer(name):grid(x, y, rows, key)
end

-- Far sleeve and upturned palm, the thumb behind the bell's rim.
part('inspection', 10, 46, {
  '.....ici......',
  'ii...isi......',
  'isccssdi......',
  '.icssdi....iii',
  '..isddi...iwli',
  '...isdi..iwlli',
  '...icsiiiwllki',
  '...icsdiwwlki.',
  '...issdwllki..',
  '....idllkki...',
  '.....iiiii....',
})
part('bellfruit', 10, 39, {
  '....iii',
  '...iti.',
  '..igi..',
  '..iGoi.',
  '.imGoi.',
  '.iGGoi.',
  'iGGoori',
  'ioorri.',
  '.iiii..',
})

-- Slate bib with a brass clasp and a tie at the waist.
part('apron', 19, 47, {
  '....iiii....',
  '...isddi....',
  '..iwlsawi...',
  '..ihwwlhwi..',
  '.iwhwwlhlli.',
  '.iGPpGpllki.',
  'iPPppppnkki.',
  'iPpppppnnni.',
  'iPpppppnnni.',
  'iPpppppnni..',
  'iPpppppnni..',
  '.ihhhhbbbi..',
  '.ibbbbbbbbi.',
  '.ipppppnnni.',
  'iPppppppnni.',
  'ipppppppnni.',
  'ippppppnnni.',
})
part('profile', 19, 40, {
  '..iiiii..',
  'iiHHhhhi.',
  '.iHhhbbbi',
  '.icchhbbi',
  '.iecsbsbi',
  'iccsssdbi',
  '.isssdbi.',
  '..icsdi..',
  '...iii...',
})
part('knotted kerchief', 19, 39, {
  '.....iiii....',
  '....iTTtti...',
  '....iTttui...',
  '...ittuuuuii.',
  '.....ibiitti.',
  '........iuui.',
  '.........iuti',
  '.........iui.',
  '..........i..',
})

-- Rolled linen sleeve. The other hand rests flat on the counter.
part('counter hand', 21, 50, {
  '.....iii...',
  '....imwwi..',
  '....iwwlli.',
  '....iwllki.',
  '....illlki.',
  '....imwwlli',
  '....iwwllki',
  '.....isddi.',
  '....icsdi..',
  '...icssdi..',
  '..icssdi...',
  '.icssdi....',
  'icssdi.....',
  'isdidi.....',
})
return s

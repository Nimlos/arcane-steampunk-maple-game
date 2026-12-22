-- Founders' Plaza florist. Right-facing 48x64 study, waist behind the counter.
-- Anchor (24,64) at (13,249). The plaza begins at column 11 of this cel.
local palette = require('palette')
for _, colour in ipairs({
  {'ink','#21182f'}, {'sun','#ffdd8a'}, {'milk','#fff1ce'},
  {'shade','#a76c63'}, {'hide','#874039'}, {'lilac','#ac88ff'},
}) do palette[#palette+1] = colour end
local s = px.sprite{w=48, h=64, palette=palette}
local key = {
  i='ink', e='outline', m='milk', w='linen_l', S='iron_l', j='iron',
  a='shade', h='hide', s='skin', r='skin_d', c='skin_l',
  G='sun', g='brass_l', b='brass', L='lilac',
  v='coat_l', p='coat', d='coat_d', t='rune_d', l='rune',
}
local function part(name, x, y, rows)
  s:layer(name):grid(x, y, rows, key)
end

-- A loose saffron wrap falls across the far shoulder.
part('shawl and dress', 13, 47, {
  '.....iiiiii.',
  '...iiggrrbi.',
  '..iGGggggggi',
  '.iGgggbbbggi',
  '.iggbbpppbgbi',
  'igbbpppppbbbi',
  'ibbpppppppddi',
  '.ippppppppddi',
  '.ipppppppddi',
  '.ipppppppddi',
  '..ipppppdddi',
  '..ibbbbbbbbi',
  '..ihhhhhhhhi',
  '.ippppppdddi',
  '.ippppppdddi',
  'ipppppppddddi',
  'ippppppdddddi',
})

-- Swept curls pinned with a violet. A brass drop marks the near ear.
part('bun', 13, 37, {
  '..iii...',
  '.imwwii.',
  'imwwSSSi',
  'iwSSSwwi',
  '.iSjjSSi',
  'iLvppji.',
  'ivGvpji.',
  '.ippji..',
  '..iii...',
})
part('profile', 17, 39, {
  '...iiii..',
  '.iiwwwwi.',
  'iwwSSwwSi',
  'iwSwSSji.',
  'iSSjrsci.',
  'ijSrresi.',
  'ijjrssrsi',
  '.iGrraai.',
  '..ihrsri.',
  '....iii..',
})

-- She lifts the cut flower clear of the counter, elbow tucked in.
part('violet sleeve', 16, 51, {
  '..iii.......',
  '.ivvpi......',
  'ivvppdi.....',
  'ivpppdi..ii.',
  'ippppdiiiGbi',
  'ippppdiGgbbi',
  '.ippppvgbi..',
  '.ippppppbi..',
  '.ipppppdi...',
  '..iddddi....',
  '...iiii.....',
})
part('spray', 23, 45, {
  '.....iii.',
  '....imwwi',
  '...iiwGSi',
  '..iLLvSi.',
  '..iGvpti.',
  '.iivpptii',
  '.iltitlli',
  '.itlttii.',
  '.iitti...',
  '..iti....',
  '..iti....',
  '.iti.....',
  '.iti.....',
  'iti......',
  'iti......',
  '.i.......',
})
part('grip and cuff', 23, 55, {
  '.iGcsi',
  'iGgrrsi',
  'pgbari.',
  'pbtiii.',
})
return s

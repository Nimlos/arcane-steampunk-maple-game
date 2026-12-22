-- Plaza fruiterer. The counter at world (79,249) hides the lower body.
-- Left-facing, 48x64. Eye y44; shoulder y50; apron ties y59.
local palette = {table.unpack((require('palette')))}
for _, colour in ipairs({
  {'ink','#21182f'}, {'copper','#f39248'}, {'red','#c35b39'},
  {'sun','#ffdd8a'}, {'milk','#fff1ce'}, {'shade','#a76c63'},
}) do palette[#palette+1] = colour end
local s = px.sprite{w=48, h=64, frames=72, palette=palette}
local key = {
  i='ink', e='outline', c='skin_l', s='skin', d='skin_d', a='shade',
  h='hair', H='hair_l', b='hair_d', t='rune', T='rune_l', u='rune_d',
  m='milk', w='linen_l', l='linen', k='linen_d',
  P='pants_l', p='pants', n='pants_d',
  G='sun', g='brass', o='copper', r='red',
}

-- The thumb and palm travel as one. Shape the elbow and the sleeve
-- separately so that the shoulder stays beneath the collar at (22,50).
local arm = {
  [-2] = {
    '.....ici......',
    'ii...isi......',
    'isccssdi......',
    '.icssdi.......',
    '..isddi.......',
    '...isdi....iii',
    '...icsi...iwli',
    '...icsi..iwlli',
    '...icsiiiwllki',
    '...issdiwwlki.',
    '....isdwllki..',
    '....idllkki...',
    '.....iiiii....',
  },
  [-1] = {
    '.....ici......',
    'ii...isi......',
    'isccssdi......',
    '.icssdi.......',
    '..isddi....iii',
    '...isdi...iwli',
    '...icsi..iwlli',
    '...icsiiiwllki',
    '...icsdiwwlki.',
    '...issdwllki..',
    '....idllkki...',
    '.....iiiii....',
  },
  [0] = {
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
  },
  [1] = {
    '.....ici......',
    'ii...isi......',
    'isccssdi...iii',
    '.icssdi...iwli',
    '..isddi..iwlli',
    '...isdiiiwllki',
    '...icsdiwwlki.',
    '...icsdwllki..',
    '....isdllki...',
    '....idlkki....',
    '.....iiii.....',
  },
  [2] = {
    '.....ici......',
    'ii...isi...iii',
    'isccssdi..iwli',
    '.icssdi..iwlli',
    '..isddiiiwllki',
    '...icsdiwwlki.',
    '...icsdwllki..',
    '....isdllki...',
    '.....idlki....',
    '......iii.....',
  },
  [3] = {
    '.....ici...iii',
    'ii...isi..iwli',
    'isccssdi.iwlli',
    '.icssdiiiwllki',
    '..icssdiwwlki.',
    '...icsdwllki..',
    '....isdllki...',
    '.....idlli....',
    '......iki.....',
    '.......i......',
  },
}
-- A bell-shaped fruit seen from three angles. The stem turns away
-- from the light and a band of orange comes around the flank.
local fruit = {
  [0] = {
    '....iii',
    '...iti.',
    '..igi..',
    '..iGoi.',
    '.imGoi.',
    '.iGGoi.',
    'iGGoori',
    'ioorri.',
    '.iiii..',
  },
  {
    '...iii.',
    '...iti.',
    '...igi.',
    '..iGoi.',
    '.imGoi.',
    '.iGoori',
    'iGGoori',
    '.ioorri',
    '..iiii.',
  },
  {
    'iii....',
    '.iti...',
    '..igi..',
    '..iGoi.',
    '..imGoi',
    '.iGGori',
    'iGGoori',
    '.ioorri',
    '..iiii.',
  },
}

-- Zero-based keys. The fruit follows the palm except during free flight.
local hand = {
  [9]=1, [10]=2, [11]=3, [12]=3, [13]=1, [14]=-2,
  [15]=-2, [16]=-1, [18]=1, [19]=1, [20]=2, [21]=3, [22]=3,
  [23]=2, [24]=1, [25]=1, [27]=-1, [28]=-1,
}
local flight = {
  [15]={1,-8}, [16]={1,-12}, [17]={0,-13}, [18]={-1,-11}, [19]={-1,-6},
}
local function draw(f)
  local function part(name, x, y, rows)
    s:cel(name,f+1):grid(x,y,rows,key)
  end
  local function between(a,b) return a <= f and f <= b end
  local lift = between(38,42) or between(52,55)
  local dy = hand[f] or (between(43,51) and -2 or lift and -1 or 0)
  local angle = (between(16,18) or between(44,50)) and 2
             or (between(15,21) or between(40,54)) and 1 or 0
  local toss = flight[f]
  local dip = between(10,12) or between(21,23) or between(56,58)
  local look = between(15,18)
  local hx = between(42,53) and -1 or 0
  local hy = dip and 1 or look and -1 or 0
  local blink = f==7 or f==24 or f==60
  part('inspection',10,46+dy,arm[dy])
  part('bellfruit',10+(toss and toss[1] or 0),39+(toss and toss[2] or dy),fruit[angle])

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
  part('profile', 19+hx, 40+hy, {
    '..iiiii..',
    'iiHHhhhi.',
    '.iHhhbbbi',
    '.icchhbbi',
    blink and '.iacsbsbi' or '.iecsbsbi',
    'iccsssdbi',
    '.isssdbi.',
    '..icsdi..',
    '...iii...',
  })
  part('knotted kerchief', 19+hx, 39+hy, {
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
  s:duration(f+1,100)
end
for f=0,71 do draw(f) end
s:tag('Inspect',1,72)
return s
